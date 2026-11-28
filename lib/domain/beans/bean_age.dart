import 'package:dial_in/domain/roast_level.dart';
import 'package:meta/meta.dart';

/// Where beans are in their life after roasting (cheat sheet bands).
enum Freshness {
  /// Still degassing: shots run wild, wait a few days.
  resting,

  /// The window to brew in.
  ideal,

  /// Past their best: flatter, less crema.
  fading,
}

/// How old beans are, and what that means for brewing.
@immutable
class BeanAge {
  const BeanAge({required this.days, required this.freshness});

  /// Whole days since roasting (0 on roast day, never negative).
  final int days;
  final Freshness freshness;

  /// The cheat sheet's bands: < 7 days resting, 7–42 days ideal, then
  /// fading. Light roasts are denser and peak later, so their window starts
  /// at 10 days and lasts 8 weeks.
  static ({int idealFrom, int idealUntil}) windowFor(RoastLevel roast) =>
      switch (roast.band) {
        RoastBand.light => (idealFrom: 10, idealUntil: 56),
        RoastBand.medium || RoastBand.dark => (idealFrom: 7, idealUntil: 42),
      };

  /// The age on [now], or `null` without a roast date. A roast date in the
  /// future counts as roasted today.
  static BeanAge? of({
    required DateTime? roastDate,
    required RoastLevel roast,
    required DateTime now,
  }) {
    if (roastDate == null) return null;
    final from = DateTime.utc(roastDate.year, roastDate.month, roastDate.day);
    final to = DateTime.utc(now.year, now.month, now.day);
    final days = to.difference(from).inDays.clamp(0, 1 << 20);
    final w = windowFor(roast);
    return BeanAge(
      days: days,
      freshness: days < w.idealFrom
          ? Freshness.resting
          : days <= w.idealUntil
          ? Freshness.ideal
          : Freshness.fading,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BeanAge && other.days == days && other.freshness == freshness;

  @override
  int get hashCode => Object.hash(days, freshness);

  @override
  String toString() => 'BeanAge($days d, ${freshness.name})';
}
