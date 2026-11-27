import 'package:meta/meta.dart';

/// How a grinder's dial is labelled, and the maths between the physical
/// reading (`2.1`, `(1) 2.1`, `−9.2`, `−(1) 9.2`) and the single signed
/// integer the app stores: **clicks from zero**.
///
/// One turn of the dial shows the big numbers [firstNumber]…[lastNumber].
/// [stepsPerNumber] clicks lead from one number to the next, so with 3 the
/// positions read `9.0 · 9.1 · 9.2`, then the next number. After the last
/// number the dial wraps to [firstNumber] again, one turn further. Every
/// dial can also turn below zero (owner decision, CLAUDE.md §13).
@immutable
class GrinderScale {
  const GrinderScale({
    this.firstNumber = 0,
    this.lastNumber = 9,
    this.stepsPerNumber = 3,
    this.maxTurns = defaultTurns,
  }) : assert(lastNumber >= firstNumber, 'lastNumber < firstNumber'),
       assert(stepsPerNumber >= 1, 'stepsPerNumber must be ≥ 1'),
       assert(maxTurns >= 1, 'maxTurns must be ≥ 1');

  static const maxStepsPerNumber = 10;

  /// Highest big number the setup offers.
  static const maxNumber = 99;

  /// Turns each way the dial allows. Not set up per grinder: generous
  /// enough for multi-turn hand grinders, harmless for one-turn dials.
  static const defaultTurns = 5;

  final int firstNumber;
  final int lastNumber;

  /// Clicks from one big number to the next (1 = no sub-steps).
  final int stepsPerNumber;

  /// Full turns possible from zero, in each direction.
  final int maxTurns;

  /// Big numbers printed on one turn.
  int get numbersPerTurn => lastNumber - firstNumber + 1;

  int get clicksPerTurn => numbersPerTurn * stepsPerNumber;

  int get minClicks => -maxTurns * clicksPerTurn;

  int get maxClicks => maxTurns * clicksPerTurn - 1;

  int clamp(int clicks) => clicks.clamp(minClicks, maxClicks);

  bool contains(int clicks) => clicks >= minClicks && clicks <= maxClicks;

  /// What the dial shows at [clicks].
  GrindReading read(int clicks) {
    if (clicks >= 0) {
      final inTurn = clicks % clicksPerTurn;
      return GrindReading(
        major: firstNumber + inTurn ~/ stepsPerNumber,
        minor: inTurn % stepsPerNumber,
        turn: clicks ~/ clicksPerTurn,
      );
    }
    final below = -clicks;
    final rest = below % clicksPerTurn;
    final inTurn = (clicksPerTurn - rest) % clicksPerTurn;
    return GrindReading(
      major: firstNumber + inTurn ~/ stepsPerNumber,
      minor: inTurn % stepsPerNumber,
      turn: below ~/ clicksPerTurn,
      negative: true,
    );
  }

  /// Inverse of [read]. Does not clamp; check with [contains].
  int clicksOf(GrindReading r) {
    final inTurn = (r.major - firstNumber) * stepsPerNumber + r.minor;
    if (!r.negative) return r.turn * clicksPerTurn + inTurn;
    final rest = (clicksPerTurn - inTurn) % clicksPerTurn;
    return -(r.turn * clicksPerTurn + rest);
  }

  /// The reading as text; see [GrindReading.format].
  String format(int clicks) =>
      read(clicks).format(showMinor: stepsPerNumber > 1);

  GrinderScale copyWith({
    int? firstNumber,
    int? lastNumber,
    int? stepsPerNumber,
    int? maxTurns,
  }) => GrinderScale(
    firstNumber: firstNumber ?? this.firstNumber,
    lastNumber: lastNumber ?? this.lastNumber,
    stepsPerNumber: stepsPerNumber ?? this.stepsPerNumber,
    maxTurns: maxTurns ?? this.maxTurns,
  );

  @override
  bool operator ==(Object other) =>
      other is GrinderScale &&
      other.firstNumber == firstNumber &&
      other.lastNumber == lastNumber &&
      other.stepsPerNumber == stepsPerNumber &&
      other.maxTurns == maxTurns;

  @override
  int get hashCode => Object.hash(
    firstNumber,
    lastNumber,
    stepsPerNumber,
    maxTurns,
  );

  @override
  String toString() =>
      'GrinderScale($firstNumber–$lastNumber, '
      '$stepsPerNumber steps, turns: $maxTurns)';
}

/// A physical dial reading.
///
/// [turn] counts the *completed* full turns, above zero or (when
/// [negative]) below it. Written `(turns) big.sub` (owner decision,
/// CLAUDE.md §13): `(1) 2.1`, `−(1) 9.2`; no prefix on the first turn.
@immutable
class GrindReading {
  const GrindReading({
    required this.major,
    required this.minor,
    this.turn = 0,
    this.negative = false,
  });

  final int major;
  final int minor;
  final int turn;
  final bool negative;

  /// The number on the dial face, e.g. `9.2`, or `9` without sub-steps.
  String face({bool showMinor = true}) =>
      showMinor ? '$major.$minor' : '$major';

  /// `2.1`, `(1) 2.1`, `−9.2` or `−(1) 9.2`.
  String format({bool showMinor = true}) {
    final f = face(showMinor: showMinor);
    final sign = negative ? '−' : '';
    return turn == 0 ? '$sign$f' : '$sign($turn) $f';
  }

  @override
  bool operator ==(Object other) =>
      other is GrindReading &&
      other.major == major &&
      other.minor == minor &&
      other.turn == turn &&
      other.negative == negative;

  @override
  int get hashCode => Object.hash(major, minor, turn, negative);

  @override
  String toString() => format();
}
