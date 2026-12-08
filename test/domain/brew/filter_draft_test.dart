import 'package:dial_in/domain/brew/filter_draft.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/pour_guide.dart';
import 'package:dial_in/domain/brew/shot_timer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final v60 = FilterTemplate.v60.recipe();
  final aero = FilterTemplate.aeroPress.recipe();
  final t0 = DateTime(2026, 12, 3, 8);

  test('editing keeps the library link and marks the draft edited', () {
    final draft = FilterDraft(recipe: v60, savedId: 7);
    final edited = draft.withRecipe(aero);
    expect(edited.recipe, aero);
    expect(edited.savedId, 7);
    expect(edited.edited, isTrue);
  });

  test('another recipe drops the library link unless it has one', () {
    final draft = FilterDraft(recipe: v60, savedId: 7);
    expect(draft.withOtherRecipe(aero).savedId, isNull);
    expect(draft.withOtherRecipe(aero, savedId: 9).savedId, 9);
    expect(draft.withOtherRecipe(aero).edited, isTrue);
  });

  test('coffee and water edits count as edits', () {
    final draft = FilterDraft(recipe: v60);
    final more = draft.withDose(400);
    expect(more.recipe.doseDg, 400);
    expect(more.recipe.waterG, v60.waterG);
    expect(more.edited, isTrue);
    expect(draft.withWater(600).recipe.waterG, 600);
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

  test('an ended brew is done at the stop time, and stays ended', () {
    final running = FilterDraft(
      recipe: v60,
    ).withTimer(ShotTimer.idle.start(t0));
    final stopAt = t0.add(const Duration(seconds: 50));
    final ended = running.withTimer(running.timer.stop(stopAt), ended: true);
    final guide = ended.guide(t0.add(const Duration(hours: 1)));
    expect(guide.isDone, isTrue);
    expect(guide.elapsed, const Duration(seconds: 50));
    expect(ended.withTimer(ended.timer).ended, isTrue);
    expect(ended.withTimer(ShotTimer.idle, ended: false).ended, isFalse);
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
    expect(
      FilterDraft(recipe: v60),
      isNot(FilterDraft(recipe: v60, ended: true)),
    );
  });
}
