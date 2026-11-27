import 'package:meta/meta.dart';

/// How a grinder's dial is labelled, and the maths between the physical
/// reading (`2.1`, `−9.2`, `−(1) 9.2`, `2.1 · turn 2`) and the single signed
/// integer the app stores: **clicks from zero**.
///
/// One turn of the dial shows the big numbers [firstNumber]…[lastNumber].
/// [stepsPerNumber] clicks lead from one number to the next, so with 3 the
/// positions read `9.0 · 9.1 · 9.2`, then the next number. After the last
/// number the dial wraps to [firstNumber] again, one turn further.
@immutable
class GrinderScale {
  const GrinderScale({
    this.firstNumber = 0,
    this.lastNumber = 9,
    this.stepsPerNumber = 3,
    this.allowNegative = false,
    this.maxTurns = 1,
  }) : assert(lastNumber >= firstNumber, 'lastNumber < firstNumber'),
       assert(stepsPerNumber >= 1, 'stepsPerNumber must be ≥ 1'),
       assert(maxTurns >= 1, 'maxTurns must be ≥ 1');

  static const maxStepsPerNumber = 10;
  static const maxTurnsLimit = 10;

  final int firstNumber;
  final int lastNumber;

  /// Clicks from one big number to the next (1 = no sub-steps).
  final int stepsPerNumber;

  /// Whether the dial can go below zero (finer than the zero mark).
  final bool allowNegative;

  /// Full turns possible from zero, in each allowed direction.
  final int maxTurns;

  /// Big numbers printed on one turn.
  int get numbersPerTurn => lastNumber - firstNumber + 1;

  int get clicksPerTurn => numbersPerTurn * stepsPerNumber;

  int get minClicks => allowNegative ? -maxTurns * clicksPerTurn : 0;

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

  /// Short form without the positive turn suffix (the UI adds a localised
  /// "· turn n"); see [GrindReading.format].
  String format(int clicks, {String Function(int turn)? turnLabel}) =>
      read(clicks).format(
        showMinor: stepsPerNumber > 1,
        turnLabel: turnLabel,
      );

  GrinderScale copyWith({
    int? firstNumber,
    int? lastNumber,
    int? stepsPerNumber,
    bool? allowNegative,
    int? maxTurns,
  }) => GrinderScale(
    firstNumber: firstNumber ?? this.firstNumber,
    lastNumber: lastNumber ?? this.lastNumber,
    stepsPerNumber: stepsPerNumber ?? this.stepsPerNumber,
    allowNegative: allowNegative ?? this.allowNegative,
    maxTurns: maxTurns ?? this.maxTurns,
  );

  @override
  bool operator ==(Object other) =>
      other is GrinderScale &&
      other.firstNumber == firstNumber &&
      other.lastNumber == lastNumber &&
      other.stepsPerNumber == stepsPerNumber &&
      other.allowNegative == allowNegative &&
      other.maxTurns == maxTurns;

  @override
  int get hashCode => Object.hash(
    firstNumber,
    lastNumber,
    stepsPerNumber,
    allowNegative,
    maxTurns,
  );

  @override
  String toString() =>
      'GrinderScale($firstNumber–$lastNumber, '
      '$stepsPerNumber steps, neg: $allowNegative, turns: $maxTurns)';
}

/// A physical dial reading.
///
/// For positive settings [turn] is the 0-based turn (shown as
/// `2.1 · turn 2` when > 0). For [negative] settings it is the number of
/// *completed* turns below zero (shown as `−(1) 9.2`).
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

  /// `2.1`, `2.1 · turn 2`, `−9.2` or `−(1) 9.2`. [turnLabel] localises the
  /// positive turn suffix (receives the 1-based turn); defaults to `turn n`.
  String format({bool showMinor = true, String Function(int turn)? turnLabel}) {
    final f = face(showMinor: showMinor);
    if (negative) return turn == 0 ? '−$f' : '−($turn) $f';
    if (turn == 0) return f;
    final label = turnLabel ?? (t) => 'turn $t';
    return '$f · ${label(turn + 1)}';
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
