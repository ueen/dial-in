import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:meta/meta.dart';

/// Where a filter brew is at a moment.
enum GuidePhase {
  /// Not started yet.
  ready,

  /// Before the first step (when a recipe starts with a wait).
  waiting,

  /// A step is on: pour to its target, or do what it says.
  step,

  /// A short step (swirl, stir, …) is done; waiting for the next one.
  pause,

  /// All steps done; the water draws down until the finish time.
  drawdown,

  /// The finish time has passed.
  done,
}

/// What the brew guide shows at [elapsed]: the current step, the next one
/// and how far along the current one is (CLAUDE.md §6.2).
///
/// It is computed from the elapsed time only, so it stays right however
/// often (or rarely) the UI asks: after the app was in the background too.
@immutable
class GuideState {
  const GuideState._({
    required this.phase,
    required this.index,
    required this.elapsed,
    required this.stepStart,
    required this.stepEnd,
    required this.finish,
    this.current,
    this.next,
  });

  /// The state of [recipe] at [elapsed]; `null` = not started.
  factory GuideState.of(FilterRecipe recipe, Duration? elapsed) {
    final finish = Duration(seconds: recipe.finishSeconds);
    final pours = recipe.pours;
    Duration at(int i) => Duration(seconds: pours[i].atSeconds);
    final first = pours.isEmpty ? null : pours.first;
    if (elapsed == null) {
      return GuideState._(
        phase: GuidePhase.ready,
        index: -1,
        elapsed: Duration.zero,
        stepStart: Duration.zero,
        stepEnd: first == null ? finish : at(0),
        finish: finish,
        next: first,
      );
    }
    var index = -1;
    for (var i = 0; i < pours.length; i++) {
      if (at(i) <= elapsed) index = i;
    }
    if (elapsed >= finish) {
      return GuideState._(
        phase: GuidePhase.done,
        index: pours.length,
        elapsed: elapsed,
        stepStart: finish,
        stepEnd: finish,
        finish: finish,
      );
    }
    if (index < 0) {
      return GuideState._(
        phase: GuidePhase.waiting,
        index: -1,
        elapsed: elapsed,
        stepStart: Duration.zero,
        stepEnd: first == null ? finish : at(0),
        finish: finish,
        next: first,
      );
    }
    final p = pours[index];
    final last = index == pours.length - 1;
    final nextAt = last ? finish : at(index + 1);
    final next = last ? null : pours[index + 1];
    // When the step's own work is over, if before the next step: an action
    // (swirl, stir, …) takes a few seconds; the last pour takes as long as
    // the step before it. Then the brew waits for the next step (or the
    // drawdown runs to the finish).
    Duration? workEnd;
    if (!p.kind.addsWater) {
      workEnd = at(index) + Duration(seconds: p.kind.actionSeconds);
    } else if (last && index > 0) {
      workEnd = at(index) + (at(index) - at(index - 1));
    }
    if (workEnd != null && workEnd < nextAt) {
      if (elapsed < workEnd) {
        return GuideState._(
          phase: GuidePhase.step,
          index: index,
          elapsed: elapsed,
          stepStart: at(index),
          stepEnd: workEnd,
          finish: finish,
          current: p,
          next: next,
        );
      }
      return GuideState._(
        phase: last ? GuidePhase.drawdown : GuidePhase.pause,
        index: last ? pours.length : index,
        elapsed: elapsed,
        stepStart: workEnd,
        stepEnd: nextAt,
        finish: finish,
        current: p,
        next: next,
      );
    }
    return GuideState._(
      phase: GuidePhase.step,
      index: index,
      elapsed: elapsed,
      stepStart: at(index),
      stepEnd: nextAt,
      finish: finish,
      current: p,
      next: next,
    );
  }

  /// A brew ended early, at [elapsed]: done, whatever the recipe says.
  factory GuideState.ended(FilterRecipe recipe, Duration elapsed) {
    final finish = Duration(seconds: recipe.finishSeconds);
    return GuideState._(
      phase: GuidePhase.done,
      index: recipe.pours.length,
      elapsed: elapsed,
      stepStart: elapsed,
      stepEnd: elapsed,
      finish: finish,
    );
  }

  final GuidePhase phase;

  /// The current step's index: −1 before the first step, `pours.length`
  /// in the drawdown and when done. A change of index = a new step (chime).
  final int index;
  final Duration elapsed;

  /// When the current step (or wait, or drawdown) started and ends.
  final Duration stepStart;
  final Duration stepEnd;
  final Duration finish;

  /// The step that is on (in the drawdown: the last pour).
  final Pour? current;

  /// The step after this one; `null` when the drawdown comes next.
  final Pour? next;

  bool get isDone => phase == GuidePhase.done;

  /// 0 → 1 over the current step.
  double get stepProgress {
    final length = (stepEnd - stepStart).inMicroseconds;
    if (length <= 0) return phase == GuidePhase.ready ? 0 : 1;
    final now = (elapsed - stepStart).inMicroseconds;
    return (now / length).clamp(0.0, 1.0);
  }

  /// Time left in the current step, never negative.
  Duration get stepLeft => _positive(stepEnd - elapsed);

  /// Time left until the finish, never negative.
  Duration get totalLeft => _positive(finish - elapsed);

  static Duration _positive(Duration d) => d.isNegative ? Duration.zero : d;

  @override
  bool operator ==(Object other) =>
      other is GuideState &&
      other.phase == phase &&
      other.index == index &&
      other.elapsed == elapsed &&
      other.stepStart == stepStart &&
      other.stepEnd == stepEnd &&
      other.finish == finish &&
      other.current == current &&
      other.next == next;

  @override
  int get hashCode => Object.hash(
    phase,
    index,
    elapsed,
    stepStart,
    stepEnd,
    finish,
    current,
    next,
  );

  @override
  String toString() => 'GuideState(${phase.name}, step $index, $elapsed)';
}
