import 'package:dial_in/domain/brew/brew_recipe.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:meta/meta.dart';

/// Which two of In · Ratio · Out are chained (CLAUDE.md §21.3). The value
/// outside the link is the free one: editing it moves the ratio, and
/// editing either linked value calculates it.
enum ChainLink {
  /// In↔Ratio (default): editing In or Ratio moves Out; editing Out moves
  /// the ratio, so In stays.
  inRatio,

  /// Ratio↔Out: editing Out or Ratio moves In; editing In moves the ratio,
  /// so Out stays.
  ratioOut,
}

/// An espresso recipe: dose In, brew ratio 1:x and yield Out.
///
/// Stored as integers in tenths (`doseDg` = decigrams, `ratioX10` = ratio
/// × 10), the resolution the UI offers, so no float drift builds up while
/// values are chained back and forth.
@immutable
class EspressoRecipe implements BrewRecipe {
  /// Out follows from In × Ratio.
  factory EspressoRecipe({required int doseDg, required int ratioX10}) {
    final d = doseDg.clamp(minDoseDg, maxDoseDg);
    final r = ratioX10.clamp(minRatioX10, maxRatioX10);
    return EspressoRecipe.exact(d, r, _out(d, r).clamp(minYieldDg, maxYieldDg));
  }

  /// All three as stored. Out may differ from In × Ratio by rounding when
  /// In was calculated from Out.
  const EspressoRecipe.exact(this.doseDg, this.ratioX10, this.yieldDg);

  /// Out given: In = Out ÷ Ratio.
  factory EspressoRecipe._fromYield(int yieldDg, int ratioX10) {
    final y = yieldDg.clamp(minYieldDg, maxYieldDg);
    final d = _in(y, ratioX10);
    if (d < minDoseDg || d > maxDoseDg) {
      // In hit its limit: keep the chain true by recomputing Out from it.
      return EspressoRecipe(doseDg: d, ratioX10: ratioX10);
    }
    return EspressoRecipe.exact(d, ratioX10, y);
  }

  /// In and Out as given; the ratio follows from them (rounded to 0.1).
  /// When that ratio is past its limits, the edited value wins (In when
  /// [doseEdited], else Out) and the other follows the clamped ratio.
  factory EspressoRecipe._fromBoth(
    int doseDg,
    int yieldDg, {
    required bool doseEdited,
  }) {
    final d = doseDg.clamp(minDoseDg, maxDoseDg);
    final y = yieldDg.clamp(minYieldDg, maxYieldDg);
    final exact = (y * 10 / d).round();
    final r = exact.clamp(minRatioX10, maxRatioX10);
    if (r == exact) return EspressoRecipe.exact(d, r, y);
    return doseEdited
        ? EspressoRecipe(doseDg: d, ratioX10: r)
        : EspressoRecipe._fromYield(y, r);
  }

  /// 16 g in, 1:2, 32 g out.
  static const standard = EspressoRecipe.exact(160, 20, 320);

  static const minDoseDg = 30;
  static const maxDoseDg = 400;
  static const minRatioX10 = 5;
  static const maxRatioX10 = 60;
  static const minYieldDg = 15;
  static const maxYieldDg = 2400;

  @override
  final int doseDg;
  @override
  final int ratioX10;
  @override
  final int yieldDg;

  double get dose => doseDg / 10;
  double get ratio => ratioX10 / 10;
  double get yield => yieldDg / 10;

  static int _out(int doseDg, int ratioX10) => (doseDg * ratioX10 / 10).round();
  static int _in(int yieldDg, int ratioX10) =>
      (yieldDg * 10 / ratioX10).round();

  /// In edited. In↔Ratio: Out = In × Ratio. Ratio↔Out: Out stays and the
  /// ratio becomes Out ÷ In.
  EspressoRecipe withDose(int doseDg, [ChainLink link = ChainLink.inRatio]) =>
      switch (link) {
        ChainLink.inRatio => EspressoRecipe(doseDg: doseDg, ratioX10: ratioX10),
        ChainLink.ratioOut => EspressoRecipe._fromBoth(
          doseDg,
          yieldDg,
          doseEdited: true,
        ),
      };

  /// Ratio edited: the unlinked value follows.
  EspressoRecipe withRatio(int ratioX10, ChainLink link) {
    final r = ratioX10.clamp(minRatioX10, maxRatioX10);
    return switch (link) {
      ChainLink.inRatio => EspressoRecipe(doseDg: doseDg, ratioX10: r),
      ChainLink.ratioOut => EspressoRecipe._fromYield(yieldDg, r),
    };
  }

  /// Out edited. In↔Ratio: In stays and the ratio becomes Out ÷ In.
  /// Ratio↔Out: In = Out ÷ Ratio.
  EspressoRecipe withYield(int yieldDg, [ChainLink link = ChainLink.inRatio]) =>
      switch (link) {
        ChainLink.inRatio => EspressoRecipe._fromBoth(
          doseDg,
          yieldDg,
          doseEdited: false,
        ),
        ChainLink.ratioOut => EspressoRecipe._fromYield(yieldDg, ratioX10),
      };

  @override
  bool operator ==(Object other) =>
      other is EspressoRecipe &&
      other.doseDg == doseDg &&
      other.ratioX10 == ratioX10 &&
      other.yieldDg == yieldDg;

  @override
  int get hashCode => Object.hash(doseDg, ratioX10, yieldDg);

  @override
  String toString() => 'EspressoRecipe($dose g, 1:$ratio, $yield g)';
}

/// A range of whole numbers for guides (seconds, °C).
typedef IntRange = ({int min, int max});

/// One-tap ratio presets. They also set the target time shown as a guide.
enum EspressoPreset {
  ristretto(ratioX10: 15, seconds: (min: 20, max: 30)),
  normale(ratioX10: 20, seconds: (min: 25, max: 35)),
  lungo(ratioX10: 35, seconds: (min: 30, max: 45)),

  /// Fast and coarse: about 1:3 in 10–15 s, ground much coarser than a
  /// normale (owner request, 2026-12-03).
  turbo(ratioX10: 30, seconds: (min: 10, max: 15), coarser: true)
  ;

  const EspressoPreset({
    required this.ratioX10,
    required this.seconds,
    this.coarser = false,
  });

  final int ratioX10;

  /// Target shot time. A guide only: taste decides.
  final IntRange seconds;

  /// Needs a clearly coarser grind than a normale.
  final bool coarser;

  /// Longest shot still taken as a turbo.
  static const turboMaxSeconds = 20;

  /// The preset a shot with [ratioX10] was pulled as (presets are not
  /// stored, Brew lights them up by ratio too). A turbo ratio that ran
  /// longer than [turboMaxSeconds] was a long normal shot, not a turbo.
  static EspressoPreset? of(int ratioX10, {Duration? shotTime}) {
    final p = values.where((p) => p.ratioX10 == ratioX10).firstOrNull;
    if (p == turbo &&
        shotTime != null &&
        shotTime > const Duration(seconds: turboMaxSeconds)) {
      return null;
    }
    return p;
  }
}

/// The cheat sheet's defaults per roast band.
@immutable
class RoastDefaults {
  const RoastDefaults._(this.ratioX10, this.ratioRange, this.tempC);

  factory RoastDefaults.of(RoastBand? band) => switch (band) {
    RoastBand.light => const RoastDefaults._(
      25,
      (min: 22, max: 30),
      (
        min: 94,
        max: 96,
      ),
    ),
    RoastBand.medium || null => const RoastDefaults._(
      20,
      (min: 20, max: 20),
      (
        min: 92,
        max: 94,
      ),
    ),
    RoastBand.dark => const RoastDefaults._(
      18,
      (min: 15, max: 20),
      (
        min: 90,
        max: 92,
      ),
    ),
  };

  /// The ratio a new recipe starts at, × 10.
  final int ratioX10;

  /// The sheet's ratio band, × 10.
  final IntRange ratioRange;

  /// Water temperature, °C.
  final IntRange tempC;

  /// Target time for a normal shot, s.
  static const IntRange seconds = (min: 25, max: 35);

  /// 16 g in at this band's ratio.
  EspressoRecipe get recipe => EspressoRecipe(doseDg: 160, ratioX10: ratioX10);
}
