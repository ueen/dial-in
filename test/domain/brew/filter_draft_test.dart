import 'package:dial_in/domain/brew/filter_draft.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/pour_guide.dart';
import 'package:dial_in/domain/brew/shot_timer.dart';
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
  final t0 = DateTime(2026, 12, 3, 8);

  test('starts without a recipe', () {
    const draft = FilterDraft();
    expect(draft.recipe, isNull);
    expect(draft.linked, isFalse);
  });

  test('picking resets the clock and keeps the link', () {
    final running = const FilterDraft()
        .toggledLink()
        .picked(recipe, savedId: 3)
        .withTimer(ShotTimer.idle.start(t0));
    final again = running.picked(recipe);
    expect(again.savedId, isNull);
    expect(again.linked, isTrue);
    expect(again.timer.isIdle, isTrue);
    expect(running.cleared().recipe, isNull);
    expect(running.cleared().linked, isTrue);
  });

  test('unlinked, coffee and water change alone', () {
    final draft = const FilterDraft().picked(recipe, savedId: 3);
    final d = draft.withDose(200);
    expect(d.recipe!.doseDg, 200);
    expect(d.recipe!.waterG, 250);
    expect(d.savedId, 3);
    final w = draft.withWater(500);
    expect(w.recipe!.doseDg, 150);
    expect(w.recipe!.waterG, 500);
    expect(w.recipe!.steps.first.toGrams, 100);
  });

  test('linked, the other one follows', () {
    final draft = const FilterDraft().picked(recipe).toggledLink();
    final d = draft.withDose(300);
    expect(d.recipe!.doseDg, 300);
    expect(d.recipe!.waterG, 500);
    final w = draft.withWater(500);
    expect(w.recipe!.doseDg, 300);
    expect(w.recipe!.waterG, 500);
  });

  test('the guide follows the clock and ends early when ended', () {
    final draft = const FilterDraft().picked(recipe);
    expect(draft.guide(t0).phase, GuidePhase.ready);
    final running = draft.withTimer(ShotTimer.idle.start(t0));
    final at = t0.add(const Duration(seconds: 50));
    expect(running.guide(at).index, 1);
    final ended = running.withTimer(running.timer.stop(at), ended: true);
    expect(ended.guide(at).isDone, isTrue);
    expect(ended.toggledLink().ended, isTrue);
  });
}
