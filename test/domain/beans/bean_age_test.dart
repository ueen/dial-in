import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/beans/bean_age.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 27, 8, 30);
  BeanAge? age(int daysAgo, [RoastLevel roast = RoastLevel.medium]) =>
      BeanAge.of(
        roastDate: DateTime(2026, 11, 27).subtract(Duration(days: daysAgo)),
        roast: roast,
        now: now,
      );

  test('no roast date → no age', () {
    expect(
      BeanAge.of(roastDate: null, roast: RoastLevel.medium, now: now),
      isNull,
    );
  });

  test('medium: < 7 days resting, 7–30 ideal, then fading', () {
    expect(age(0), const BeanAge(days: 0, freshness: Freshness.resting));
    expect(age(6)?.freshness, Freshness.resting);
    expect(age(7)?.freshness, Freshness.ideal);
    expect(age(30)?.freshness, Freshness.ideal);
    expect(age(31)?.freshness, Freshness.fading);
  });

  test('dark roasts are ready and fade sooner', () {
    expect(age(3, RoastLevel.dark)?.freshness, Freshness.resting);
    expect(age(4, RoastLevel.dark)?.freshness, Freshness.ideal);
    expect(age(21, RoastLevel.dark)?.freshness, Freshness.ideal);
    expect(age(22, RoastLevel.dark)?.freshness, Freshness.fading);
  });

  test('light roasts peak later', () {
    expect(age(8, RoastLevel.light)?.freshness, Freshness.resting);
    expect(age(10, RoastLevel.mediumLight)?.freshness, Freshness.ideal);
    expect(age(42, RoastLevel.extremelyLight)?.freshness, Freshness.ideal);
    expect(age(43, RoastLevel.light)?.freshness, Freshness.fading);
  });

  test('counts calendar days, whatever the time of day', () {
    final late = BeanAge.of(
      roastDate: DateTime(2026, 11, 26, 23, 59),
      roast: RoastLevel.medium,
      now: DateTime(2026, 11, 27, 0, 1),
    );
    expect(late?.days, 1);
    // Across the end of daylight saving time (25 h day in Europe).
    final dst = BeanAge.of(
      roastDate: DateTime(2026, 10, 20),
      roast: RoastLevel.medium,
      now: DateTime(2026, 10, 27),
    );
    expect(dst?.days, 7);
  });

  test('a roast date in the future counts as today', () {
    expect(age(-3)?.days, 0);
  });

  test('drafts trim the title and drop the time of day', () {
    final d = BeanDraft(
      roastLevel: RoastLevel.dark,
      title: '  ',
      roastDate: DateTime(2026, 11, 20, 14, 5),
    );
    expect(d.cleanTitle, isNull);
    expect(d.cleanRoastDate, DateTime(2026, 11, 20));
    expect(
      const BeanDraft(roastLevel: RoastLevel.dark, title: ' K ').cleanTitle,
      'K',
    );
  });
}
