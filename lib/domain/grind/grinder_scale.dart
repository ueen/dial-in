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
///
/// [higherIsFiner] says which way grinds finer. Most dials grind finer
/// towards lower numbers; some go the other way.
///
/// **Ticks** (CLAUDE.md §16.2, docs/adr/0010): stored positions are
/// [ticksPerClick] ticks per click, so a [continuous] grinder (most
/// electric ones) can sit between two clicks (just past one, half way or
/// almost at the next). The reading only shows that it is between clicks,
/// with a trailing dot: `2.1·`. Stepped grinders snap to clicks.
@immutable
class GrinderScale {
  const GrinderScale({
    this.firstNumber = 0,
    this.lastNumber = 9,
    this.stepsPerNumber = 3,
    this.maxTurns = defaultTurns,
    this.higherIsFiner = false,
    this.continuous = true,
  }) : assert(lastNumber >= firstNumber, 'lastNumber < firstNumber'),
       assert(stepsPerNumber >= 1, 'stepsPerNumber must be ≥ 1'),
       assert(maxTurns >= 1, 'maxTurns must be ≥ 1');

  static const maxStepsPerNumber = 10;

  /// Stored resolution: ticks per click.
  static const ticksPerClick = 4;

  /// What a position past a click adds to the reading, by ticks past it.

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

  /// `true` if higher numbers grind finer.
  final bool higherIsFiner;

  /// `true` if the dial turns freely between clicks; `false` if it snaps.
  final bool continuous;

  /// The click direction that grinds finer: −1 or +1.
  int get finerSign => higherIsFiner ? 1 : -1;

  /// [clicks] moved [by] clicks finer (negative [by] = coarser), clamped.
  int finer(int clicks, [int by = 1]) => clamp(clicks + by * finerSign);

  /// Same numbers and clicks, so stored click values keep their reading.
  bool sameNotation(GrinderScale other) =>
      other.firstNumber == firstNumber &&
      other.lastNumber == lastNumber &&
      other.stepsPerNumber == stepsPerNumber;

  /// Moves a click value to the [to] scale so it keeps its reading
  /// (`2.1` stays `2.1`) when a grinder's setup is edited. Numbers or
  /// sub-steps that no longer exist are clamped to the nearest one.
  int remapTo(int clicks, GrinderScale to) {
    if (sameNotation(to)) return to.clamp(clicks);
    final r = read(clicks);
    final fitted = GrindReading(
      major: r.major.clamp(to.firstNumber, to.lastNumber),
      minor: r.minor.clamp(0, to.stepsPerNumber - 1),
      turn: r.turn,
      negative: r.negative,
    );
    return to.clamp(to.clicksOf(fitted));
  }

  // ── Ticks: the stored positions ──────────────────────────────────────

  int get ticksPerTurn => clicksPerTurn * ticksPerClick;

  int get minTicks => minClicks * ticksPerClick;

  /// The last click; a continuous dial cannot go past it either.
  int get maxTicks => maxClicks * ticksPerClick;

  /// The click a tick position is at or just past (floors, also below 0).
  static int clickOf(int ticks) =>
      (ticks - ticks % ticksPerClick) ~/ ticksPerClick;

  /// Ticks past [clickOf], 0…3.
  static int restOf(int ticks) => ticks % ticksPerClick;

  static int ticksOf(int clicks) => clicks * ticksPerClick;

  /// Clamped, and rounded to the nearest click on a stepped dial.
  int snap(int ticks) {
    final t = continuous
        ? ticks
        : ((ticks / ticksPerClick).round() * ticksPerClick);
    return t.clamp(minTicks, maxTicks);
  }

  /// The nearest whole click, clamped: guesses (other beans, taste fixes,
  /// the dose guess) never land between clicks, even on a continuous
  /// dial. A tie goes [tie]'s way (its sign; up when 0).
  int toClick(int ticks, {int tie = 0}) {
    final rest = restOf(ticks);
    final down = ticks - rest;
    final int t;
    if (rest == 0) {
      t = ticks;
    } else if (rest * 2 < ticksPerClick) {
      t = down;
    } else if (rest * 2 > ticksPerClick || tie >= 0) {
      t = down + ticksPerClick;
    } else {
      t = down;
    }
    return t.clamp(minTicks, maxTicks);
  }

  /// [ticks] moved [byClicks] clicks finer (negative = coarser), on a
  /// whole click: from between two clicks, a half-way tie goes on in the
  /// direction of the move.
  int finerTicks(int ticks, [int byClicks = 1]) {
    final move = byClicks * finerSign * ticksPerClick;
    return toClick(ticks + move, tie: move);
  }

  /// [remapTo] for tick positions: the reading of the click is kept, and so
  /// are the ticks past it when the new dial is continuous.
  int remapTicksTo(int ticks, GrinderScale to) =>
      to.snap(ticksOf(remapTo(clickOf(ticks), to)) + restOf(ticks));

  /// The reading as text at a tick position: `2.1`, or `2.1·` anywhere
  /// between two clicks (the exact tick is only kept internally).
  String formatTicks(int ticks) =>
      format(clickOf(ticks)) + (restOf(ticks) == 0 ? '' : '·');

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
    bool? higherIsFiner,
    bool? continuous,
  }) => GrinderScale(
    firstNumber: firstNumber ?? this.firstNumber,
    lastNumber: lastNumber ?? this.lastNumber,
    stepsPerNumber: stepsPerNumber ?? this.stepsPerNumber,
    maxTurns: maxTurns ?? this.maxTurns,
    higherIsFiner: higherIsFiner ?? this.higherIsFiner,
    continuous: continuous ?? this.continuous,
  );

  @override
  bool operator ==(Object other) =>
      other is GrinderScale &&
      other.firstNumber == firstNumber &&
      other.lastNumber == lastNumber &&
      other.stepsPerNumber == stepsPerNumber &&
      other.maxTurns == maxTurns &&
      other.higherIsFiner == higherIsFiner &&
      other.continuous == continuous;

  @override
  int get hashCode => Object.hash(
    firstNumber,
    lastNumber,
    stepsPerNumber,
    maxTurns,
    higherIsFiner,
    continuous,
  );

  @override
  String toString() =>
      'GrinderScale($firstNumber–$lastNumber, '
      '$stepsPerNumber steps, turns: $maxTurns'
      '${higherIsFiner ? ', higher is finer' : ''}'
      '${continuous ? '' : ', stepped'})';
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

  /// The number on the dial face, e.g. `9.2`. Full numbers are round:
  /// `9`, never `9.0`.
  String face({bool showMinor = true}) =>
      showMinor && minor != 0 ? '$major.$minor' : '$major';

  /// `2.1`, `(1) 2`, `−9.2` or `−(1) 9.2`.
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
