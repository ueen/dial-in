import 'dart:math' as math;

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
    final last = index == pours.length - 1;
    final stepEnd = last ? finish : at(index + 1);
    // The last step ends when the next one would have come (its pour takes
    // as long as the step before it), then the drawdown runs to the finish.
    if (last && index > 0) {
      final pourLength = at(index) - at(index - 1);
      if (elapsed >= at(index) + pourLength &&
          at(index) + pourLength < finish) {
        return GuideState._(
          phase: GuidePhase.drawdown,
          index: pours.length,
          elapsed: elapsed,
          stepStart: at(index) + pourLength,
          stepEnd: finish,
          finish: finish,
          current: pours[index],
        );
      }
      return GuideState._(
        phase: GuidePhase.step,
        index: index,
        elapsed: elapsed,
        stepStart: at(index),
        stepEnd: Duration(
          microseconds: math.min(
            (at(index) + pourLength).inMicroseconds,
            finish.inMicroseconds,
          ),
        ),
        finish: finish,
        current: pours[index],
      );
    }
    return GuideState._(
      phase: GuidePhase.step,
      index: index,
      elapsed: elapsed,
      stepStart: at(index),
      stepEnd: stepEnd,
      finish: finish,
      current: pours[index],
      next: last ? null : pours[index + 1],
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
