import 'package:dial_in/domain/brew/shot_timer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime(2026, 12, 3, 8);
  DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

  test('idle until started', () {
    expect(ShotTimer.idle.isIdle, isTrue);
    expect(ShotTimer.idle.measured(at(5000)), isNull);
  });

  test('time comes from the start timestamp, not from ticks', () {
    final running = ShotTimer.idle.start(t0);
    expect(running.isRunning, isTrue);
    // Backgrounded for 27.4 s: nothing ticked, the time is still right.
    expect(running.elapsed(at(27400)), const Duration(milliseconds: 27400));
    expect(running.start(at(1000)), running, reason: 'start twice is a no-op');
  });

  test('stop banks the time; a restart adds to it', () {
    final stopped = ShotTimer.idle.start(t0).stop(at(10000));
    expect(stopped.isRunning, isFalse);
    expect(stopped.elapsed(at(99999)), const Duration(seconds: 10));
    final again = stopped.start(at(20000)).stop(at(25000));
    expect(again.measured(at(30000)), const Duration(seconds: 15));
  });

  test('a clock that jumps back never goes negative', () {
    final running = ShotTimer.idle.start(at(5000));
    expect(running.elapsed(t0), Duration.zero);
  });
}
