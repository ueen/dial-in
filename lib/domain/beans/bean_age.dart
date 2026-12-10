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

  /// Rest and fade per roast (sources in README, "Freshness").
  ///
  /// Fade: the SCA's literature review on staling (Sage 2012) puts the
  /// fastest loss of freshness in the first month after roasting, so a
  /// medium roast leaves its window after 30 days. Porosity speeds up
  /// staling (same review) and darker roasts are more porous and degas
  /// faster (Wang 2014), so dark roasts fade sooner and light ones later.
  ///
  /// Rest: whole beans release most of their CO2 over one to two weeks,
  /// darker roasts faster (Wang 2014, Weibull scale 190–335 h), so the
  /// window opens after about a week for medium. The exact days per band
  /// are judgement; neither source splits staling by roast level.
  static ({int idealFrom, int idealUntil}) windowFor(RoastLevel roast) =>
      switch (roast.band) {
        RoastBand.light => (idealFrom: 10, idealUntil: 42),
        RoastBand.medium => (idealFrom: 7, idealUntil: 30),
        RoastBand.dark => (idealFrom: 4, idealUntil: 21),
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
