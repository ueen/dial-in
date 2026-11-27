import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grind_suggestion.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const grinder = Grinder(
    id: 1,
    name: 'Hand',
    scale: GrinderScale(maxTurns: 3),
    espressoHint: 12,
  );

  test('the last saved setting wins', () {
    expect(
      suggestGrind(
        grinder: grinder,
        method: BrewMethod.espresso,
        roast: RoastLevel.light,
        lastSavedClicks: 20,
      ),
      const GrindSuggestion(20, SuggestionSource.lastSaved),
    );
  });

  test('then the grinder hint, adjusted for roast', () {
    GrindSuggestion s(RoastLevel? r) =>
        suggestGrind(grinder: grinder, method: BrewMethod.espresso, roast: r);
    expect(s(null), const GrindSuggestion(12, SuggestionSource.grinderHint));
    expect(s(RoastLevel.medium).clicks, 12);
    expect(s(RoastLevel.light).clicks, 10, reason: 'lighter = finer');
    expect(s(RoastLevel.extremelyDark).clicks, 15, reason: 'darker = coarser');
  });

  test('then a guess in the range per method', () {
    final espresso = suggestGrind(grinder: grinder, method: BrewMethod.filter);
    expect(espresso.source, SuggestionSource.rangeGuess);
    expect(espresso.clicks, 54); // 60 % of 90 clicks
    const noHint = Grinder(id: 2, name: 'E', scale: GrinderScale());
    expect(
      suggestGrind(grinder: noHint, method: BrewMethod.espresso).clicks,
      8, // 25 % of 30 clicks
    );
  });

  test('suggestions stay inside the range', () {
    const g = Grinder(id: 3, name: 'X', scale: GrinderScale(), espressoHint: 0);
    expect(
      suggestGrind(
        grinder: g,
        method: BrewMethod.espresso,
        roast: RoastLevel.extremelyLight,
      ).clicks,
      0,
    );
  });

  test('roast offset scales with the number of steps', () {
    const fine = Grinder(
      id: 4,
      name: 'F',
      scale: GrinderScale(stepsPerNumber: 9),
    );
    expect(roastOffset(fine, RoastLevel.dark), 6);
    expect(roastOffset(grinder, RoastLevel.dark), 2);
  });
}
