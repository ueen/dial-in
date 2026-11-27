import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grind_suggestion.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const scale = GrinderScale(); // 0–9, 3 steps → 30 clicks per turn
  var nextId = 1;
  GrindSetting saved(int? beanId, int clicks, {int daysAgo = 0}) =>
      GrindSetting(
        id: nextId++,
        beanId: beanId,
        grinderId: 1,
        method: BrewMethod.espresso,
        clicks: clicks,
        savedAt: DateTime(2026, 11, 27).subtract(Duration(days: daysAgo)),
      );

  final roasts = {
    1: RoastLevel.medium,
    2: RoastLevel.light,
    3: RoastLevel.dark,
    4: RoastLevel.medium,
  };
  RoastLevel? roastOf(int? id) => roasts[id];

  test('nothing saved yet → no suggestion', () {
    expect(
      suggestGrind(
        scale: scale,
        history: const [],
        beanId: 1,
        roast: RoastLevel.medium,
      ),
      isNull,
    );
  });

  test('the newest setting for this bean wins', () {
    final history = [saved(1, 7), saved(2, 3), saved(1, 9, daysAgo: 1)];
    expect(
      suggestGrind(
        scale: scale,
        history: history,
        beanId: 1,
        roast: RoastLevel.medium,
        roastOf: roastOf,
      ),
      const GrindSuggestion(7, SuggestionSource.thisBean),
    );
  });

  test('otherwise learned from other beans, adjusted for roast', () {
    // Bean 4 (medium) is new. Bean 1 (medium) sat at 10, bean 2 (light)
    // at 6 → as medium +2 = 8, bean 3 (dark) at 14 → as medium −2 = 12.
    final history = [saved(1, 10), saved(2, 6), saved(3, 14), saved(1, 2)];
    final s = suggestGrind(
      scale: scale,
      history: history,
      beanId: 4,
      roast: RoastLevel.medium,
      roastOf: roastOf,
    );
    expect(
      s,
      const GrindSuggestion(10, SuggestionSource.otherBeans, basedOn: 3),
    );
  });

  test('median of an even count is rounded', () {
    final s = suggestGrind(
      scale: scale,
      history: [saved(1, 10), saved(4, 13)],
      beanId: 2,
      roastOf: roastOf,
    );
    // No roast for the new bean → no shift: median of 10 and 13.
    expect(s?.clicks, 12);
    expect(s?.basedOn, 2);
  });

  test('suggestions stay inside the range', () {
    const tiny = GrinderScale(maxTurns: 1); // −30 … 29
    final s = suggestGrind(
      scale: tiny,
      history: [saved(3, -29)],
      beanId: 2,
      roast: RoastLevel.extremelyLight,
      roastOf: roastOf,
    );
    expect(s?.clicks, tiny.minClicks);
  });

  test('roast offset scales with the number of steps', () {
    const fine = GrinderScale(stepsPerNumber: 9);
    expect(roastOffset(fine, RoastLevel.medium, RoastLevel.dark), 6);
    expect(roastOffset(scale, RoastLevel.medium, RoastLevel.dark), 2);
    expect(roastOffset(scale, RoastLevel.medium, RoastLevel.light), -2);
    const coarse = GrinderScale(stepsPerNumber: 1);
    expect(roastOffset(coarse, RoastLevel.medium, RoastLevel.light), -2);
  });

  test('roast offset follows the finer direction', () {
    const flipped = GrinderScale(higherIsFiner: true);
    expect(roastOffset(flipped, RoastLevel.medium, RoastLevel.light), 2);
    expect(roastOffset(flipped, RoastLevel.medium, RoastLevel.dark), -2);
  });
}
