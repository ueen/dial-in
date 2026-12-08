import 'dart:math' as math;

import 'package:dial_in/domain/brew/brew_recipe.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:meta/meta.dart';

/// The brewer a filter recipe is made for (CLAUDE.md §6.2).
enum Dripper { v60, kalita, chemex, origami, aeroPress, switchValve, other }

/// What a step of a filter recipe asks for. Bloom and pour add water; the
/// others are things to do at that moment.
enum PourKind {
  bloom,
  pour,
  stir,
  swirl,

  /// Open the valve of an immersion brewer (Switch, Clever).
  release,
  press
  ;

  bool get addsWater => this == bloom || this == pour;

  /// How long the action takes, in seconds: a swirl or a stir is over in
  /// a few seconds, a gentle press takes about half a minute. The guide
  /// then waits for the next step. Pours last until the next step.
  int get actionSeconds => switch (this) {
    bloom || pour => 0,
    stir || swirl => 5,
    release => 3,
    press => 30,
  };
}

/// One step: at [atSeconds], pour up to [toGrams] of water in total
/// (cumulative), or do what [kind] says. [note] is the recipe author's.
@immutable
class Pour {
  const Pour({
    required this.atSeconds,
    required this.toGrams,
    this.kind = PourKind.pour,
    this.note,
  });

  final int atSeconds;

  /// Total water in the brewer after this step, in grams.
  final int toGrams;
  final PourKind kind;
  final String? note;

  Pour copyWith({int? atSeconds, int? toGrams, PourKind? kind, String? note}) =>
      Pour(
        atSeconds: atSeconds ?? this.atSeconds,
        toGrams: toGrams ?? this.toGrams,
        kind: kind ?? this.kind,
        note: note ?? this.note,
      );

  Pour withoutNote() =>
      Pour(atSeconds: atSeconds, toGrams: toGrams, kind: kind);

  @override
  bool operator ==(Object other) =>
      other is Pour &&
      other.atSeconds == atSeconds &&
      other.toGrams == toGrams &&
      other.kind == kind &&
      other.note == note;

  @override
  int get hashCode => Object.hash(atSeconds, toGrams, kind, note);

  @override
  String toString() => 'Pour(${atSeconds}s → $toGrams g, ${kind.name})';
}

/// A filter recipe: coffee, water, water temperature and the pours, in
/// time order (CLAUDE.md §6.2). Coffee and water are what the recipe
/// says; the ratio is only worked out where something needs it.
///
/// The pours are kept tidy: sorted by time, water never goes down and never
/// past the recipe's total.
@immutable
class FilterRecipe implements BrewRecipe {
  factory FilterRecipe({
    required int doseDg,
    required int waterG,
    required List<Pour> pours,
    String name = '',
    Dripper dripper = Dripper.v60,
    int tempC = 93,
    int? finishSeconds,
  }) {
    final d = doseDg.clamp(minDoseDg, maxDoseDg);
    final water = waterG.clamp(minWaterG, maxWaterG);
    final tidy = _tidy(pours, water);
    final last = tidy.isEmpty ? 0 : tidy.last.atSeconds;
    return FilterRecipe._(
      name: name.trim().substring(0, math.min(name.trim().length, maxName)),
      dripper: dripper,
      doseDg: d,
      waterG: water,
      tempC: tempC.clamp(minTempC, maxTempC),
      finishSeconds: (finishSeconds ?? last + 60).clamp(
        math.max(last + 5, minFinish),
        maxFinish,
      ),
      pours: List.unmodifiable(tidy),
    );
  }

  /// Coffee and water poured as [plan]'s pulses.
  factory FilterRecipe.planned({
    required int doseDg,
    required int waterG,
    required PulsePlan plan,
    String name = '',
    Dripper dripper = Dripper.v60,
    int tempC = 93,
  }) => FilterRecipe(
    name: name,
    dripper: dripper,
    doseDg: doseDg,
    waterG: waterG,
    tempC: tempC,
    pours: plan.pours(doseDg: doseDg, waterG: waterG),
    finishSeconds: plan.finishSeconds,
  );

  const FilterRecipe._({
    required this.name,
    required this.dripper,
    required this.doseDg,
    required this.waterG,
    required this.tempC,
    required this.finishSeconds,
    required this.pours,
  });

  static const minDoseDg = 50;
  static const maxDoseDg = 1000;
  static const minWaterG = 50;
  static const maxWaterG = 2000;
  static const minTempC = 70;
  static const maxTempC = 100;
  static const minFinish = 30;
  static const maxFinish = 900;
  static const maxPours = 24;
  static const maxName = 40;
  static const maxNote = 80;

  /// The author's name for it; may be empty.
  final String name;
  final Dripper dripper;
  @override
  final int doseDg;

  /// Total water, in whole grams.
  final int waterG;
  final int tempC;

  /// When the cup should be done (drawdown finished), in seconds.
  final int finishSeconds;
  final List<Pour> pours;

  /// The water, in decigrams, as the common [BrewRecipe] yield.
  @override
  int get yieldDg => waterG * 10;

  /// Water per gram of coffee, × 10, worked out from the two (`1:16.7`):
  /// for the grind guess and the brew log, never stored in the recipe.
  @override
  int get ratioX10 => (waterG * 100 / doseDg).round();

  static List<Pour> _tidy(List<Pour> pours, int water) {
    final sorted = [...pours.take(maxPours)]
      ..sort((a, b) => a.atSeconds.compareTo(b.atSeconds));
    var level = 0;
    return [
      for (final p in sorted)
        () {
          final note = p.note?.trim();
          level = p.kind.addsWater
              ? p.toGrams.clamp(level, water)
              : math.min(level, water);
          return Pour(
            atSeconds: p.atSeconds.clamp(0, maxFinish),
            toGrams: level,
            kind: p.kind,
            note: note == null || note.isEmpty
                ? null
                : note.substring(0, math.min(note.length, maxNote)),
          );
        }(),
    ];
  }

  /// Pours scaled to new total water, so the steps keep their shape.
  List<Pour> _scaled(int newWater) {
    final old = waterG;
    if (old == 0) return pours;
    return [
      for (final p in pours)
        p.copyWith(toGrams: (p.toGrams * newWater / old).round()),
    ];
  }

  FilterRecipe copyWith({
    String? name,
    Dripper? dripper,
    int? tempC,
    int? finishSeconds,
    List<Pour>? pours,
  }) => FilterRecipe(
    name: name ?? this.name,
    dripper: dripper ?? this.dripper,
    doseDg: doseDg,
    waterG: waterG,
    tempC: tempC ?? this.tempC,
    finishSeconds: finishSeconds ?? this.finishSeconds,
    pours: pours ?? this.pours,
  );

  /// Coffee edited: the water and the pours stay as they are.
  FilterRecipe withDose(int doseDg) => FilterRecipe(
    name: name,
    dripper: dripper,
    doseDg: doseDg,
    waterG: waterG,
    tempC: tempC,
    finishSeconds: finishSeconds,
    pours: pours,
  );

  /// Water edited: the pours scale with it, so the steps keep their shape.
  FilterRecipe withWater(int waterG) {
    final w = waterG.clamp(minWaterG, maxWaterG);
    return FilterRecipe(
      name: name,
      dripper: dripper,
      doseDg: doseDg,
      waterG: w,
      tempC: tempC,
      finishSeconds: finishSeconds,
      pours: _scaled(w),
    );
  }

  /// The water of the last pour; less than [waterG] when the pours don't
  /// add up yet.
  int get pouredG => pours.isEmpty ? 0 : pours.last.toGrams;

  @override
  bool operator ==(Object other) =>
      other is FilterRecipe &&
      other.name == name &&
      other.dripper == dripper &&
      other.doseDg == doseDg &&
      other.waterG == waterG &&
      other.tempC == tempC &&
      other.finishSeconds == finishSeconds &&
      _samePours(other.pours, pours);

  static bool _samePours(List<Pour> a, List<Pour> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    name,
    dripper,
    doseDg,
    waterG,
    tempC,
    finishSeconds,
    Object.hashAll(pours),
  );

  @override
  String toString() =>
      'FilterRecipe("$name", ${dripper.name}, ${doseDg / 10} g, '
      '$waterG g water, $tempC °C, ${pours.length} pours)';
}

/// The quick builder (CLAUDE.md §6.2): a bloom of [bloomX10] / 10 × the
/// coffee for [bloomSeconds], then [pulses] equal pours every
/// [intervalSeconds], and [drawdownSeconds] after the last pulse's slot.
@immutable
class PulsePlan {
  const PulsePlan({
    this.bloomX10 = 25,
    this.bloomSeconds = 45,
    this.pulses = 4,
    this.intervalSeconds = 30,
    this.drawdownSeconds = 45,
  });

  /// Bloom water per gram of coffee, × 10; 0 = no bloom.
  final int bloomX10;
  final int bloomSeconds;
  final int pulses;
  final int intervalSeconds;
  final int drawdownSeconds;

  static const minPulses = 1;
  static const maxPulses = 10;

  int get _start => bloomX10 == 0 ? 0 : bloomSeconds;

  int get finishSeconds => _start + pulses * intervalSeconds + drawdownSeconds;

  List<Pour> pours({required int doseDg, required int waterG}) {
    final n = pulses.clamp(minPulses, maxPulses);
    final bloom = bloomX10 == 0
        ? 0
        : math.min((doseDg * bloomX10 / 100).round(), waterG);
    return [
      if (bloomX10 > 0)
        Pour(atSeconds: 0, toGrams: bloom, kind: PourKind.bloom),
      for (var i = 1; i <= n; i++)
        Pour(
          atSeconds: _start + (i - 1) * intervalSeconds,
          toGrams: bloom + ((waterG - bloom) * i / n).round(),
        ),
    ];
  }

  PulsePlan copyWith({
    int? bloomX10,
    int? bloomSeconds,
    int? pulses,
    int? intervalSeconds,
  }) => PulsePlan(
    bloomX10: bloomX10 ?? this.bloomX10,
    bloomSeconds: bloomSeconds ?? this.bloomSeconds,
    pulses: (pulses ?? this.pulses).clamp(minPulses, maxPulses),
    intervalSeconds: intervalSeconds ?? this.intervalSeconds,
    drawdownSeconds: drawdownSeconds,
  );

  @override
  bool operator ==(Object other) =>
      other is PulsePlan &&
      other.bloomX10 == bloomX10 &&
      other.bloomSeconds == bloomSeconds &&
      other.pulses == pulses &&
      other.intervalSeconds == intervalSeconds &&
      other.drawdownSeconds == drawdownSeconds;

  @override
  int get hashCode => Object.hash(
    bloomX10,
    bloomSeconds,
    pulses,
    intervalSeconds,
    drawdownSeconds,
  );
}

/// Water for 15 g of coffee and water temperature, by roast band: lighter
/// roasts like more water and hotter water.
@immutable
class FilterDefaults {
  const FilterDefaults._(this.waterG, this.tempC);

  factory FilterDefaults.of(RoastBand? band) => switch (band) {
    RoastBand.light => const FilterDefaults._(250, 95),
    RoastBand.medium || null => const FilterDefaults._(240, 93),
    RoastBand.dark => const FilterDefaults._(225, 89),
  };

  /// Water for the 15 g starter, in grams.
  final int waterG;
  final int tempC;
}

/// Ready-made recipes: James Hoffmann's one-cup V60, his V60 and his
/// AeroPress, as Timer.Coffee publishes them
/// (github.com/antonkarliner/timer-coffee, assets/data/seed/recipes.json).
///
/// Coffee, water and timing are the author's. Only the water temperature
/// follows the roast: 95 °C, and 90 °C for dark roasts.
enum FilterTemplate {
  /// 15 g, 250 g: bloom with 20 %, then four pours of 20 % every 20 s.
  v60OneCup,

  /// 30 g, 500 g: bloom with 2 × the coffee, pour to 60 %, then to 100 %,
  /// stir, swirl, done by 3:30.
  v60,

  /// 11 g, 200 g: all the water at once, steep, swirl, press gently.
  aeroPress
  ;

  /// A plain starting point for a new recipe (no one's signature): a
  /// bloom and four even pulses, water and temperature from the roast.
  static FilterRecipe starter([RoastBand? band]) {
    final d = FilterDefaults.of(band);
    return FilterRecipe.planned(
      doseDg: 150,
      waterG: d.waterG,
      tempC: d.tempC,
      plan: const PulsePlan(),
    );
  }

  FilterRecipe recipe([RoastBand? band]) {
    final tempC = band == RoastBand.dark ? 90 : 95;
    switch (this) {
      case v60OneCup:
        return FilterRecipe(
          name: 'Hoffmann V60 · 1 cup',
          doseDg: 150,
          waterG: 250,
          tempC: tempC,
          pours: const [
            Pour(atSeconds: 0, toGrams: 50, kind: PourKind.bloom),
            Pour(atSeconds: 10, toGrams: 50, kind: PourKind.swirl),
            Pour(atSeconds: 45, toGrams: 100),
            Pour(atSeconds: 70, toGrams: 150),
            Pour(atSeconds: 90, toGrams: 200),
            Pour(atSeconds: 110, toGrams: 250),
            Pour(atSeconds: 120, toGrams: 250, kind: PourKind.swirl),
          ],
          finishSeconds: 180,
        );
      case v60:
        return FilterRecipe(
          name: 'Hoffmann V60',
          doseDg: 300,
          waterG: 500,
          tempC: tempC,
          pours: const [
            Pour(atSeconds: 0, toGrams: 60, kind: PourKind.bloom),
            Pour(atSeconds: 10, toGrams: 60, kind: PourKind.swirl),
            Pour(atSeconds: 45, toGrams: 300),
            Pour(atSeconds: 75, toGrams: 500),
            Pour(atSeconds: 105, toGrams: 500, kind: PourKind.stir),
            Pour(atSeconds: 115, toGrams: 500, kind: PourKind.swirl),
          ],
          finishSeconds: 210,
        );
      case aeroPress:
        return FilterRecipe(
          name: 'Hoffmann AeroPress',
          dripper: Dripper.aeroPress,
          doseDg: 110,
          waterG: 200,
          tempC: tempC,
          pours: const [
            Pour(atSeconds: 0, toGrams: 200),
            Pour(atSeconds: 135, toGrams: 200, kind: PourKind.swirl),
            Pour(atSeconds: 175, toGrams: 200, kind: PourKind.press),
          ],
          finishSeconds: 205,
        );
    }
  }
}
