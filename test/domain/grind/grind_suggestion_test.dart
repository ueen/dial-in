import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grind_suggestion.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const scale = GrinderScale(); // 0–9, 3 steps → 30 clicks per turn
  const tpc = GrinderScale.ticksPerClick;
  final now = DateTime(2026, 11, 27);
  var nextId = 1;
  // Written in clicks for readability, stored in ticks.
  GrindSetting saved(
    int? beanId,
    int clicks, {
    int daysAgo = 0,
    bool good = true,
    bool planned = false,
    bool confirmed = false,
  }) => GrindSetting(
    id: nextId++,
    beanId: beanId,
    grinderId: 1,
    method: BrewMethod.espresso,
    ticks: GrinderScale.ticksOf(clicks),
    savedAt: now.subtract(Duration(days: daysAgo)),
    good: good,
    planned: planned,
    confirmed: confirmed,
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
        now: now,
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
        now: now,
        scale: scale,
        history: history,
        beanId: 1,
        roast: RoastLevel.medium,
        roastOf: roastOf,
      ),
      const GrindSuggestion(7 * tpc, SuggestionSource.thisBean),
    );
  });

  test("this bean's good setting beats a newer try", () {
    final history = [saved(1, 5, good: false), saved(1, 8, daysAgo: 1)];
    expect(
      suggestGrind(now: now, scale: scale, history: history, beanId: 1)?.ticks,
      8 * tpc,
    );
    expect(
      suggestGrind(
        now: now,
        scale: scale,
        history: [saved(1, 5, good: false)],
        beanId: 1,
      )?.ticks,
      5 * tpc,
      reason: 'without a good one, pick up from the newest try',
    );
  });

  test('a planned fix beats an older good setting', () {
    final history = [
      saved(1, 6, good: false, planned: true),
      saved(1, 8, daysAgo: 1),
    ];
    expect(
      suggestGrind(now: now, scale: scale, history: history, beanId: 1)?.ticks,
      6 * tpc,
    );
  });

  test("other beans' tries do not count", () {
    final history = [saved(1, 5, good: false), saved(2, 9, good: false)];
    expect(
      suggestGrind(now: now, scale: scale, history: history, beanId: 3),
      isNull,
    );
  });

  test('otherwise learned from other beans, adjusted for roast', () {
    // Bean 4 (medium) is new. Bean 1 (medium) sat at 10, bean 2 (light)
    // at 6 → as medium +2 = 8, bean 3 (dark) at 14 → as medium −2 = 12.
    final history = [saved(1, 10), saved(2, 6), saved(3, 14), saved(1, 2)];
    final s = suggestGrind(
      now: now,
      scale: scale,
      history: history,
      beanId: 4,
      roast: RoastLevel.medium,
      roastOf: roastOf,
    );
    expect(
      s,
      const GrindSuggestion(
        10 * tpc,
        SuggestionSource.otherBeans,
        basedOn: 3,
      ),
    );
  });

  test("this bean's setting keeps its sub-click", () {
    final between = GrindSetting(
      id: nextId++,
      beanId: 1,
      grinderId: 1,
      method: BrewMethod.espresso,
      ticks: GrinderScale.ticksOf(10) + 1,
      savedAt: DateTime(2026, 11, 27),
      planned: true,
    );
    expect(
      suggestGrind(
        now: now,
        scale: scale,
        history: [between],
        beanId: 1,
      )?.ticks,
      10 * tpc + 1,
    );
    expect(
      suggestGrind(
        now: now,
        scale: const GrinderScale(continuous: false),
        history: [between],
        beanId: 1,
      )?.ticks,
      10 * tpc,
      reason: 'a stepped grinder snaps to clicks',
    );
  });

  test('median of an even count is rounded', () {
    final s = suggestGrind(
      now: now,
      scale: scale,
      history: [saved(1, 10), saved(4, 13)],
      beanId: 2,
      roastOf: roastOf,
    );
    // No roast for the new bean → no shift: median of 10 and 13 clicks,
    // 11.5, and suggestions are whole clicks: 12.
    expect(s?.ticks, 12 * tpc);
    final stepped = suggestGrind(
      now: now,
      scale: const GrinderScale(continuous: false),
      history: [saved(1, 10), saved(4, 13)],
      beanId: 2,
      roastOf: roastOf,
    );
    expect(
      stepped?.ticks,
      12 * tpc,
      reason: 'a stepped grinder snaps to clicks',
    );
    expect(s?.basedOn, 2);
  });

  test('suggestions stay inside the range', () {
    const tiny = GrinderScale(maxTurns: 1); // −30 … 29
    final s = suggestGrind(
      now: now,
      scale: tiny,
      history: [saved(3, -29)],
      beanId: 2,
      roast: RoastLevel.extremelyLight,
      roastOf: roastOf,
    );
    expect(s?.ticks, tiny.minTicks);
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

  test('a tasted sweet spot counts twice in the median', () {
    // Three medium beans: a plain Finish at 10 and 20, a sweet spot at 12.
    final history = [
      saved(1, 10),
      saved(4, 20, daysAgo: 1),
      saved(5, 12, daysAgo: 2, confirmed: true),
    ];
    final s = suggestGrind(
      now: now,
      scale: scale,
      history: history,
      beanId: 9,
      roast: RoastLevel.medium,
      roastOf: (id) => RoastLevel.medium,
    );
    // 10, 12, 12, 20 → between the two 12s.
    expect(
      s,
      const GrindSuggestion(12 * tpc, SuggestionSource.otherBeans, basedOn: 3),
    );
  });

  test('the guess follows the range: old grinds and strays drop out', () {
    // Twelve recent brews of bean 4 near 20, one stray of bean 2 at 40,
    // and bean 3 brewed near 10 long ago: only bean 4 counts.
    final history = [
      for (var i = 0; i < 11; i++) saved(4, 20 + i % 2, daysAgo: i),
      saved(2, 40, daysAgo: 3),
      for (var i = 0; i < 4; i++) saved(3, 10, daysAgo: 120 + i),
    ];
    final s = suggestGrind(
      now: now,
      scale: scale,
      history: history,
      beanId: 1,
    );
    expect(s?.ticks, GrinderScale.ticksOf(20));
    expect(s?.basedOn, 1);
  });

  test('a sparse brewer keeps old beans in the guess', () {
    // One brew a month, for months: the newest ten still count.
    final history = [
      saved(4, 20, daysAgo: 30),
      saved(3, 22, daysAgo: 200),
    ];
    expect(
      suggestGrind(
        now: now,
        scale: scale,
        history: history,
        beanId: 1,
      )?.basedOn,
      2,
    );
  });
}
