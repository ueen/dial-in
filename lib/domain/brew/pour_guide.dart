import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:meta/meta.dart';

/// Where a filter brew is at a moment.
enum GuidePhase {
  /// Not started yet.
  ready,

  /// A step is on: do what it says until its time is up.
  step,

  /// The last step is over.
  done,
}

/// What the brew guide shows at [elapsed]: the current step, the next one
/// and how far along the current one is (CLAUDE.md §6.2).
///
/// Steps run one after the other for their durations. It is computed from
/// the elapsed time only, so it stays right however often (or rarely) the
/// UI asks: after the app was in the background too.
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
    final steps = recipe.steps;
    final finish = Duration(seconds: recipe.totalSeconds);
    final first = steps.firstOrNull;
    if (elapsed == null) {
      return GuideState._(
        phase: GuidePhase.ready,
        index: -1,
        elapsed: Duration.zero,
        stepStart: Duration.zero,
        stepEnd: Duration(seconds: first?.seconds ?? 0),
        finish: finish,
        next: first,
      );
    }
    if (elapsed >= finish) {
      return GuideState.ended(recipe, elapsed, finish: finish);
    }
    var start = 0;
    var i = 0;
    while (Duration(seconds: start + steps[i].seconds) <= elapsed) {
      start += steps[i].seconds;
      i++;
    }
    return GuideState._(
      phase: GuidePhase.step,
      index: i,
      elapsed: elapsed,
      stepStart: Duration(seconds: start),
      stepEnd: Duration(seconds: start + steps[i].seconds),
      finish: finish,
      current: steps[i],
      next: i + 1 < steps.length ? steps[i + 1] : null,
    );
  }

  /// Done at [elapsed]: the last step is over, or the brew was ended early.
  factory GuideState.ended(
    FilterRecipe recipe,
    Duration elapsed, {
    Duration? finish,
  }) => GuideState._(
    phase: GuidePhase.done,
    index: recipe.steps.length,
    elapsed: elapsed,
    stepStart: elapsed,
    stepEnd: elapsed,
    finish: finish ?? Duration(seconds: recipe.totalSeconds),
  );

  final GuidePhase phase;

  /// The current step's index: −1 before the start, `steps.length` when
  /// done. A change of index = a new step (chime).
  final int index;
  final Duration elapsed;

  /// When the current step started and ends.
  final Duration stepStart;
  final Duration stepEnd;
  final Duration finish;

  /// The step that is on.
  final RecipeStep? current;

  /// The step after this one; `null` after the last.
  final RecipeStep? next;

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
