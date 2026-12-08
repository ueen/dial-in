import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/pour_guide.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Bloom 0 s, pulses 45 / 75 / 105 / 135 s, finish 210 s.
  final v60 = FilterTemplate.starter();
  GuideState at(num seconds) => GuideState.of(
    v60,
    Duration(milliseconds: (seconds * 1000).round()),
  );

  test('ready before the start: the first step is next', () {
    final s = GuideState.of(v60, null);
    expect(s.phase, GuidePhase.ready);
    expect(s.index, -1);
    expect(s.next, v60.pours.first);
    expect(s.stepProgress, 0);
  });

  test('the bloom runs until the first pulse', () {
    final s = at(15);
    expect(s.phase, GuidePhase.step);
    expect(s.index, 0);
    expect(s.current!.kind, PourKind.bloom);
    expect(s.next, v60.pours[1]);
    expect(s.stepLeft, const Duration(seconds: 30));
    expect(s.stepProgress, closeTo(1 / 3, 1e-9));
    expect(s.totalLeft, const Duration(seconds: 195));
  });

  test('a new step starts exactly at its time', () {
    expect(at(44.9).index, 0);
    expect(at(45).index, 1);
    expect(at(45).current!.toGrams, 89);
  });

  test('the last pour lasts one interval, then the drawdown', () {
    final last = at(140);
    expect(last.phase, GuidePhase.step);
    expect(last.index, 4);
    expect(last.next, isNull);
    expect(last.stepEnd, const Duration(seconds: 165));
    final draw = at(170);
    expect(draw.phase, GuidePhase.drawdown);
    expect(draw.index, v60.pours.length);
    expect(draw.current, v60.pours.last);
    expect(draw.stepLeft, const Duration(seconds: 40));
  });

  test('done at the finish, and it stays done', () {
    expect(at(210).isDone, isTrue);
    expect(at(9999).isDone, isTrue);
    expect(at(9999).totalLeft, Duration.zero);
    expect(at(9999).stepProgress, 1);
  });

  test('a recipe that starts with a wait', () {
    final r = FilterRecipe(
      doseDg: 150,
      waterG: 240,
      pours: const [Pour(atSeconds: 10, toGrams: 240)],
      finishSeconds: 60,
    );
    final s = GuideState.of(r, const Duration(seconds: 5));
    expect(s.phase, GuidePhase.waiting);
    expect(s.next, r.pours.first);
    expect(s.stepLeft, const Duration(seconds: 5));
    // A single pour has no length to copy: it lasts until the finish.
    final one = GuideState.of(r, const Duration(seconds: 30));
    expect(one.phase, GuidePhase.step);
    expect(one.stepEnd, const Duration(seconds: 60));
  });

  test('a long last step (press, release) runs to the finish', () {
    final aero = FilterTemplate.aeroPress.recipe();
    final s = GuideState.of(aero, const Duration(seconds: 190));
    expect(s.phase, GuidePhase.step);
    expect(s.current!.kind, PourKind.press);
    expect(s.stepEnd, Duration(seconds: aero.finishSeconds));
  });

  test('a swirl takes a few seconds, then a wait until the next step', () {
    final r = FilterTemplate.v60OneCup.recipe();
    final swirl = GuideState.of(r, const Duration(seconds: 12));
    expect(swirl.phase, GuidePhase.step);
    expect(swirl.current!.kind, PourKind.swirl);
    expect(swirl.stepEnd, const Duration(seconds: 15));

    final wait = GuideState.of(r, const Duration(seconds: 20));
    expect(wait.phase, GuidePhase.pause);
    expect(wait.index, 1, reason: 'the same step, so no new chime');
    expect(wait.stepStart, const Duration(seconds: 15));
    expect(wait.stepEnd, const Duration(seconds: 45));
    expect(wait.next, r.pours[2]);

    // The last swirl goes straight into the drawdown.
    final draw = GuideState.of(r, const Duration(seconds: 130));
    expect(draw.phase, GuidePhase.drawdown);
    expect(draw.stepEnd, Duration(seconds: r.finishSeconds));
  });

  test('ended early: done at the time it was ended', () {
    final s = GuideState.ended(v60, const Duration(seconds: 50));
    expect(s.isDone, isTrue);
    expect(s.index, v60.pours.length);
    expect(s.elapsed, const Duration(seconds: 50));
  });
}
