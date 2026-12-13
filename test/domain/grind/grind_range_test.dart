import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grind_range.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const scale = GrinderScale(); // 3 clicks per number
  var nextId = 1;
  GrindSetting good(int clicks, {int? beanId}) => GrindSetting(
    id: nextId++,
    beanId: beanId,
    grinderId: 1,
    method: BrewMethod.espresso,
    ticks: GrinderScale.ticksOf(clicks),
    savedAt: DateTime(2026, 12),
    good: true,
  );

  test('too few grinds: nothing is left out', () {
    final s = [good(10), good(11), good(12), good(40)];
    expect(grindOutliers(scale: scale, settings: s), isEmpty);
  });

  test('a stray setting far off the rest is left out', () {
    final stray = good(40);
    final s = [good(10), good(11), good(11), good(12), good(13), stray];
    expect(grindOutliers(scale: scale, settings: s), {stray.id});
  });

  test('a tight cluster keeps neighbours a click away', () {
    final s = [for (var i = 0; i < 5; i++) good(10), good(12)];
    expect(grindOutliers(scale: scale, settings: s), isEmpty);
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
    expect(
      grindOutliers(scale: scale, settings: s, roastOf: (id) => roasts[id]),
      isEmpty,
    );
    expect(grindOutliers(scale: scale, settings: s), isNotEmpty);
  });
}
