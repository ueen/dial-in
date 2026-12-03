import 'package:meta/meta.dart';

/// A stopwatch that keeps the right time when the app is in the background:
/// it stores when it started, not how often it ticked (CLAUDE.md §6.2).
@immutable
class ShotTimer {
  const ShotTimer({this.startedAt, this.banked = Duration.zero});

  /// When the current run started; `null` while stopped.
  final DateTime? startedAt;

  /// Time from earlier runs, before the last stop.
  final Duration banked;

  static const idle = ShotTimer();

  bool get isRunning => startedAt != null;

  bool get isIdle => !isRunning && banked == Duration.zero;

  Duration elapsed(DateTime now) {
    final start = startedAt;
    if (start == null) return banked;
    final run = now.difference(start);
    return banked + (run.isNegative ? Duration.zero : run);
  }

  ShotTimer start(DateTime now) =>
      isRunning ? this : ShotTimer(startedAt: now, banked: banked);

  ShotTimer stop(DateTime now) =>
      isRunning ? ShotTimer(banked: elapsed(now)) : this;

  /// The measured time, or `null` when the timer never ran.
  Duration? measured(DateTime now) => isIdle ? null : elapsed(now);

  @override
  bool operator ==(Object other) =>
      other is ShotTimer &&
      other.startedAt == startedAt &&
      other.banked == banked;

  @override
  int get hashCode => Object.hash(startedAt, banked);
}
