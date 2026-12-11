import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/pour_guide.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final recipe = FilterRecipe(
    doseDg: 150,
    waterG: 250,
    steps: const [
      RecipeStep('Bloom', 45, toGrams: 50),
      RecipeStep('Pour', 30, toGrams: 250),
      RecipeStep('Drip', 60),
    ],
  );
  GuideState at(int s) => GuideState.of(recipe, Duration(seconds: s));

  test('before the start the first step is next', () {
    final g = GuideState.of(recipe, null);
    expect(g.phase, GuidePhase.ready);
    expect(g.index, -1);
    expect(g.next, recipe.steps.first);
    expect(g.stepProgress, 0);
    expect(g.totalLeft, const Duration(seconds: 135));
  });

  test('steps follow each other by duration', () {
    expect(at(0).index, 0);
    expect(at(44).index, 0);
    expect(at(45).index, 1);
    expect(at(45).current, recipe.steps[1]);
    expect(at(45).next, recipe.steps[2]);
    expect(at(75).index, 2);
    expect(at(75).next, isNull);
  });

  test('progress and time left within a step', () {
    final g = at(60);
    expect(g.stepStart, const Duration(seconds: 45));
    expect(g.stepEnd, const Duration(seconds: 75));
    expect(g.stepProgress, closeTo(0.5, 1e-9));
    expect(g.stepLeft, const Duration(seconds: 15));
    expect(g.totalLeft, const Duration(seconds: 75));
  });

  test('draining after the last step, until it is ended', () {
    final g = at(135);
    expect(g.isDraining, isTrue);
    expect(g.isDone, isFalse);
    expect(g.index, recipe.steps.length);
    expect(g.current, isNull);
    expect(g.totalLeft, Duration.zero);
    expect(g.stepProgress, 1);
    expect(at(500).isDraining, isTrue);
  });

  test('ended early is done at that moment', () {
    final g = GuideState.ended(recipe, const Duration(seconds: 20));
    expect(g.isDone, isTrue);
    expect(g.elapsed, const Duration(seconds: 20));
    expect(g.finish, const Duration(seconds: 135));
  });

  test('a recipe without steps drains at once', () {
    final empty = FilterRecipe(doseDg: 150, waterG: 250, steps: const []);
    expect(GuideState.of(empty, null).phase, GuidePhase.ready);
    expect(GuideState.of(empty, Duration.zero).isDraining, isTrue);
  });
  group('drawdown', () {
    const finish = Duration(seconds: 180);
    const last = Duration(seconds: 120);
    Drawdown? of(int s) => Drawdown.of(
      Duration(seconds: s),
      finish: finish,
      lastStepStart: last,
    );

    test('on time within the tolerance either side', () {
      expect(of(180), Drawdown.onTime);
      expect(of(166), Drawdown.onTime);
      expect(of(195), Drawdown.onTime);
    });

    test('fast or slow past it', () {
      expect(of(150), Drawdown.fast);
      expect(of(200), Drawdown.slow);
    });

    test('ended before the last step is an abort, not a drawdown', () {
      expect(of(90), isNull);
    });
  });
}
