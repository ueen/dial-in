import 'package:dial_in/domain/brew/filter_draft.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/pour_guide.dart';
import 'package:dial_in/domain/brew/shot_timer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final v60 = FilterTemplate.v60.recipe();
  final kalita = FilterTemplate.kalita.recipe();
  final t0 = DateTime(2026, 12, 3, 8);

  test('editing keeps the library link and marks the draft edited', () {
    final draft = FilterDraft(recipe: v60, savedId: 7);
    final edited = draft.withRecipe(kalita);
    expect(edited.recipe, kalita);
    expect(edited.savedId, 7);
    expect(edited.edited, isTrue);
  });

  test('another recipe drops the library link unless it has one', () {
    final draft = FilterDraft(recipe: v60, savedId: 7);
    expect(draft.withOtherRecipe(kalita).savedId, isNull);
    expect(draft.withOtherRecipe(kalita, savedId: 9).savedId, 9);
    expect(draft.withOtherRecipe(kalita).edited, isTrue);
  });

  test('dose and ratio change the water and count as edits', () {
    final draft = FilterDraft(recipe: v60);
    final more = draft.withDose(200);
    expect(more.recipe.doseDg, 200);
    expect(more.recipe.waterG, greaterThan(v60.waterG));
    expect(more.edited, isTrue);
    expect(draft.withRatio(170).recipe.ratioX10, 170);
  });

  test('the timer keeps recipe, edits and link', () {
    final draft = FilterDraft(recipe: v60, edited: true, savedId: 3);
    final running = draft.withTimer(ShotTimer.idle.start(t0));
    expect(running.recipe, v60);
    expect(running.edited, isTrue);
    expect(running.savedId, 3);
    expect(running.timer.isRunning, isTrue);
  });

  test('the guide is ready while idle and follows the clock after', () {
    final draft = FilterDraft(recipe: v60);
    expect(draft.guide(t0).phase, GuidePhase.ready);
    final running = draft.withTimer(ShotTimer.idle.start(t0));
    final second = v60.pours[1].atSeconds;
    final guide = running.guide(t0.add(Duration(seconds: second + 1)));
    expect(guide.index, 1);
    final done = running.guide(
      t0.add(Duration(seconds: v60.finishSeconds + 1)),
    );
    expect(done.isDone, isTrue);
  });

  test('equality covers every field', () {
    expect(FilterDraft(recipe: v60), FilterDraft(recipe: v60));
    expect(
      FilterDraft(recipe: v60),
      isNot(FilterDraft(recipe: v60, savedId: 1)),
    );
    expect(
      FilterDraft(recipe: v60),
      isNot(FilterDraft(recipe: v60, edited: true)),
    );
  });
}
