import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grind_range.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const scale = GrinderScale(); // 3 clicks per number
  final now = DateTime(2026, 12, 13);
  var nextId = 1;
  GrindSetting good(int clicks, {int? beanId, int daysAgo = 0}) => GrindSetting(
    id: nextId++,
    beanId: beanId,
    grinderId: 1,
    method: BrewMethod.espresso,
    ticks: GrinderScale.ticksOf(clicks),
    savedAt: now.subtract(Duration(days: daysAgo)),
    good: true,
  );
  GrindSpread spread(
    List<GrindSetting> s, {
    RoastLevel? Function(int?)? roastOf,
  }) => grindSpread(scale: scale, settings: s, now: now, roastOf: roastOf);

  test('too few grinds: nothing is a stray', () {
    final s = [good(10), good(11), good(12), good(40)];
    final result = spread(s);
    expect(result.faded, isEmpty);
    expect(result.hidden, isEmpty);
  });

  test('a stray setting far off the rest fades', () {
    final stray = good(40);
    final s = [good(10), good(11), good(11), good(12), good(13), stray];
    final result = spread(s);
    expect(result.faded, {stray.id});
    expect(result.hidden, isEmpty);
  });

  test('a tight cluster keeps neighbours a click away', () {
    final s = [for (var i = 0; i < 5; i++) good(10), good(12)];
    expect(spread(s).faded, isEmpty);
  });

  test('a light and a dark roast are not strays for their roast', () {
    final roasts = {1: RoastLevel.extremelyLight, 2: RoastLevel.extremelyDark};
    // Three stops either way are three clicks finer or coarser.
    final s = [
      good(12),
      good(12),
      good(12),
      good(12),
      good(7, beanId: 1),
      good(17, beanId: 2),
    ];
    expect(spread(s, roastOf: (id) => roasts[id]).faded, isEmpty);
    expect(spread(s).faded, isNotEmpty);
  });

  test('a sparse brewer keeps the newest ten, however old', () {
    // One brew a month: all ten count, the stray only fades.
    final stray = good(40, daysAgo: 300);
    final s = [
      for (var i = 0; i < 9; i++) good(10 + i % 2, daysAgo: 30 * i),
      stray,
    ];
    final result = spread(s);
    expect(result.faded, {stray.id});
    expect(result.hidden, isEmpty);
  });

  test('old grinds fade, old strays go, and the range follows', () {
    // Twelve recent grinds near 20, older ones near 10 and one at 40.
    final recent = [for (var i = 0; i < 12; i++) good(20 + i % 2, daysAgo: i)];
    final before = [for (var i = 0; i < 6; i++) good(10, daysAgo: 90 + i)];
    final stray = good(40, daysAgo: 100);
    final near = good(21, daysAgo: 120);
    final result = spread([...recent, ...before, stray, near]);
    // The old cluster is now far off the recent one: gone, like the stray.
    expect(result.hidden, {...before.map((s) => s.id), stray.id});
    // An old grind still in range just fades.
    expect(result.faded, {near.id});
  });
}
