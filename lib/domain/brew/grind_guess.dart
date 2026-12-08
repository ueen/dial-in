import 'dart:math' as math;

import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:meta/meta.dart';

/// How a guess was made.
enum GuessBasis {
  /// The damped bed-depth model from one good shot (docs/adr/0009).
  model,

  /// A dose → grind line fitted to this bean's good shots.
  learned,
}

@immutable
class GrindGuess {
  const GrindGuess({
    required this.ticks,
    required this.reference,
    required this.basis,
  });

  /// Suggested position, in ticks.
  final int ticks;

  /// The good shot the guess starts from.
  final Brew reference;
  final GuessBasis basis;

  @override
  bool operator ==(Object other) =>
      other is GrindGuess &&
      other.ticks == ticks &&
      other.reference == reference &&
      other.basis == basis;

  @override
  int get hashCode => Object.hash(ticks, reference, basis);

  @override
  String toString() => 'GrindGuess($ticks, ${basis.name}, from $reference)';
}

/// Exponent on the dose ratio: a deeper bed needs a wider gap, about with
/// the square root (Darcy flow through a bed, damped; see ADR 0009).
const doseExponent = 0.5;

/// Exponent on the brew ratio: more water at the same flow takes longer,
/// so a longer ratio gets a slightly wider gap.
const ratioExponent = 0.25;

/// Guesses the grind for a new dose and ratio from the good shots of one
/// bean × grinder (espresso), newest first. Returns `null` without a good
/// shot that recorded its grind, or when nothing changed.
///
/// The gap between the burrs is taken as the distance from the dial's fine
/// end (zero for dials that grind finer towards lower numbers). With two
/// or more good shots at different doses, a dose → grind line fitted to
/// them replaces the model's dose term.
GrindGuess? guessGrind({
  required GrinderScale scale,
  required List<Brew> goodShots,
  required int doseDg,
  required int ratioX10,
}) {
  final shots = [
    for (final b in goodShots)
      if (b.grindTicks != null) b,
  ];
  if (shots.isEmpty) return null;
  final ref = shots.first;
  final refTicks = ref.grindTicks!;
  if (ref.recipe.doseDg == doseDg && ref.recipe.ratioX10 == ratioX10) {
    return null;
  }

  final fineEnd = scale.higherIsFiner ? scale.ticksPerTurn : 0;
  final coarser = -scale.finerSign;
  double gapOf(num ticks) => (ticks - fineEnd) * coarser.toDouble();
  double ticksOf(double gap) => fineEnd + gap * coarser;

  /// Moves a position as if its ratio changed from [from] to [to].
  double ratioMove(double ticks, int from, int to) {
    final gap = gapOf(ticks);
    if (gap <= 0) return ticks;
    return ticksOf(gap * math.pow(to / from, ratioExponent));
  }

  // Learned: fit ticks = a + b·ln(dose) to the good shots, after moving
  // each one to the new ratio with the model.
  final points = [
    for (final s in shots)
      (
        x: math.log(s.recipe.doseDg),
        y: ratioMove(s.grindTicks!.toDouble(), s.recipe.ratioX10, ratioX10),
      ),
  ];
  final doses = {for (final s in shots) s.recipe.doseDg};
  if (doses.length >= 2) {
    final n = points.length;
    final mx = points.map((p) => p.x).reduce((a, b) => a + b) / n;
    final my = points.map((p) => p.y).reduce((a, b) => a + b) / n;
    var sxy = 0.0;
    var sxx = 0.0;
    for (final p in points) {
      sxy += (p.x - mx) * (p.y - my);
      sxx += (p.x - mx) * (p.x - mx);
    }
    final b = sxy / sxx;
    // A bigger dose must not grind finer; otherwise the data is noise.
    if (b * coarser > 0) {
      final y = my + b * (math.log(doseDg) - mx);
      return GrindGuess(
        ticks: scale.toClick(y.round()),
        reference: ref,
        basis: GuessBasis.learned,
      );
    }
  }

  final gap = gapOf(refTicks);
  if (gap <= 0) {
    // At or past the fine end, the model has nothing to scale.
    return null;
  }
  final factor =
      math.pow(doseDg / ref.recipe.doseDg, doseExponent) *
      math.pow(ratioX10 / ref.recipe.ratioX10, ratioExponent);
  return GrindGuess(
    ticks: scale.toClick(ticksOf(gap * factor).round()),
    reference: ref,
    basis: GuessBasis.model,
  );
}
