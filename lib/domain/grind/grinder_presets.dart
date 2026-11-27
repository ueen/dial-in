import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';

/// Starting points for the grinder dialog: typical dial layouts, no brands.
enum GrinderPreset {
  /// Hand grinder whose dial shows 0–9 and turns several times.
  handMultiTurn(
    GrinderType.hand,
    GrinderScale(maxTurns: 3),
  ),

  /// Hand grinder that can also go below zero.
  handNegative(
    GrinderType.hand,
    GrinderScale(allowNegative: true, maxTurns: 2),
  ),

  /// Electric grinder with a numbered collar (0–50 in half steps).
  electricCollar(
    GrinderType.electric,
    GrinderScale(lastNumber: 50, stepsPerNumber: 2),
  ),

  /// Electric grinder with plain numbered steps (1–40).
  electricSteps(
    GrinderType.electric,
    GrinderScale(firstNumber: 1, lastNumber: 40, stepsPerNumber: 1),
  )
  ;

  const GrinderPreset(this.type, this.scale);

  final GrinderType type;
  final GrinderScale scale;
}
