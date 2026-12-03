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

/// A filter recipe: coffee, ratio, water temperature and the pours, in
/// time order (CLAUDE.md §6.2).
///
/// The pours are kept tidy: sorted by time, water never goes down and never
/// past the recipe's total.
@immutable
class FilterRecipe implements BrewRecipe {
  factory FilterRecipe({
    required int doseDg,
    required int ratioX10,
    required List<Pour> pours,
    String name = '',
    Dripper dripper = Dripper.v60,
    int tempC = 93,
    int? finishSeconds,
  }) {
    final d = doseDg.clamp(minDoseDg, maxDoseDg);
    final r = ratioX10.clamp(minRatioX10, maxRatioX10);
    final water = _water(d, r);
    final tidy = _tidy(pours, water);
    final last = tidy.isEmpty ? 0 : tidy.last.atSeconds;
    return FilterRecipe._(
      name: name.trim().substring(0, math.min(name.trim().length, maxName)),
      dripper: dripper,
      doseDg: d,
      ratioX10: r,
      tempC: tempC.clamp(minTempC, maxTempC),
      finishSeconds: (finishSeconds ?? last + 60).clamp(
        math.max(last + 5, minFinish),
        maxFinish,
      ),
      pours: List.unmodifiable(tidy),
    );
  }

  /// Dose and ratio from [plan]'s pulses.
  factory FilterRecipe.planned({
    required int doseDg,
    required int ratioX10,
    required PulsePlan plan,
    String name = '',
    Dripper dripper = Dripper.v60,
    int tempC = 93,
  }) {
    final water = _water(doseDg, ratioX10);
    return FilterRecipe(
      name: name,
      dripper: dripper,
      doseDg: doseDg,
      ratioX10: ratioX10,
      tempC: tempC,
      pours: plan.pours(doseDg: doseDg, waterG: water),
      finishSeconds: plan.finishSeconds,
    );
  }

  const FilterRecipe._({
    required this.name,
    required this.dripper,
    required this.doseDg,
    required this.ratioX10,
    required this.tempC,
    required this.finishSeconds,
    required this.pours,
  });

  static const minDoseDg = 50;
  static const maxDoseDg = 1000;
  static const minRatioX10 = 100;
  static const maxRatioX10 = 200;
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
  @override
  final int ratioX10;
  final int tempC;

  /// When the cup should be done (drawdown finished), in seconds.
  final int finishSeconds;
  final List<Pour> pours;

  /// Total water, in whole grams.
  int get waterG => _water(doseDg, ratioX10);

  /// The water, in decigrams, as the common [BrewRecipe] yield.
  @override
  int get yieldDg => waterG * 10;

  static int _water(int doseDg, int ratioX10) =>
      (doseDg * ratioX10 / 100).round();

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
    ratioX10: ratioX10,
    tempC: tempC ?? this.tempC,
    finishSeconds: finishSeconds ?? this.finishSeconds,
    pours: pours ?? this.pours,
  );

  /// Coffee edited: water follows the ratio, and the pours scale with it.
  FilterRecipe withDose(int doseDg) => _resized(doseDg, ratioX10);

  /// Ratio edited: water follows, and the pours scale with it.
  FilterRecipe withRatio(int ratioX10) => _resized(doseDg, ratioX10);

  FilterRecipe _resized(int doseDg, int ratioX10) {
    final d = doseDg.clamp(minDoseDg, maxDoseDg);
    final r = ratioX10.clamp(minRatioX10, maxRatioX10);
    return FilterRecipe(
      name: name,
      dripper: dripper,
      doseDg: d,
      ratioX10: r,
      tempC: tempC,
      finishSeconds: finishSeconds,
      pours: _scaled(_water(d, r)),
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
      other.ratioX10 == ratioX10 &&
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
    ratioX10,
    tempC,
    finishSeconds,
    Object.hashAll(pours),
  );

  @override
  String toString() =>
      'FilterRecipe("$name", ${dripper.name}, ${doseDg / 10} g, '
      '1:${ratioX10 / 10}, $tempC °C, ${pours.length} pours)';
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

/// Ratio and water temperature for filter, by roast band: lighter roasts
/// like more water and hotter water.
@immutable
class FilterDefaults {
  const FilterDefaults._(this.ratioX10, this.tempC);

  factory FilterDefaults.of(RoastBand? band) => switch (band) {
    RoastBand.light => const FilterDefaults._(165, 95),
    RoastBand.medium || null => const FilterDefaults._(160, 93),
    RoastBand.dark => const FilterDefaults._(150, 89),
  };

  final int ratioX10;
  final int tempC;
}

/// Ready-made recipes: James Hoffmann's one-cup V60, his V60 and his
/// AeroPress, as Timer.Coffee publishes them
/// (github.com/antonkarliner/timer-coffee, assets/data/seed/recipes.json).
///
/// Dose, water and timing are the author's. The ratio is the nearest tenth
/// (60 g/l → 1:16.7). Only the water temperature follows the roast: 95 °C,
/// and 90 °C for dark roasts.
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
  /// bloom and four even pulses, ratio and temperature from the roast.
  static FilterRecipe starter([RoastBand? band]) {
    final d = FilterDefaults.of(band);
    return FilterRecipe.planned(
      doseDg: 150,
      ratioX10: d.ratioX10,
      tempC: d.tempC,
      plan: const PulsePlan(),
    );
  }

  FilterRecipe recipe([RoastBand? band]) {
    final tempC = band == RoastBand.dark ? 90 : 95;
    switch (this) {
      case v60OneCup:
        final w = FilterRecipe._water(150, 167);
        int part(int fifths) => (w * fifths / 5).round();
        return FilterRecipe(
          name: 'Hoffmann V60 · 1 cup',
          doseDg: 150,
          ratioX10: 167,
          tempC: tempC,
          pours: [
            Pour(atSeconds: 0, toGrams: part(1), kind: PourKind.bloom),
            Pour(atSeconds: 10, toGrams: part(1), kind: PourKind.swirl),
            Pour(atSeconds: 45, toGrams: part(2)),
            Pour(atSeconds: 70, toGrams: part(3)),
            Pour(atSeconds: 90, toGrams: part(4)),
            Pour(atSeconds: 110, toGrams: w),
            Pour(atSeconds: 120, toGrams: w, kind: PourKind.swirl),
          ],
          finishSeconds: 180,
        );
      case v60:
        final w = FilterRecipe._water(300, 167);
        return FilterRecipe(
          name: 'Hoffmann V60',
          doseDg: 300,
          ratioX10: 167,
          tempC: tempC,
          pours: [
            const Pour(atSeconds: 0, toGrams: 60, kind: PourKind.bloom),
            const Pour(atSeconds: 10, toGrams: 60, kind: PourKind.swirl),
            Pour(atSeconds: 45, toGrams: (w * 0.6).round()),
            Pour(atSeconds: 75, toGrams: w),
            Pour(atSeconds: 105, toGrams: w, kind: PourKind.stir),
            Pour(atSeconds: 115, toGrams: w, kind: PourKind.swirl),
          ],
          finishSeconds: 210,
        );
      case aeroPress:
        final w = FilterRecipe._water(110, 182);
        return FilterRecipe(
          name: 'Hoffmann AeroPress',
          dripper: Dripper.aeroPress,
          doseDg: 110,
          ratioX10: 182,
          tempC: tempC,
          pours: [
            Pour(atSeconds: 0, toGrams: w),
            Pour(atSeconds: 135, toGrams: w, kind: PourKind.swirl),
            Pour(atSeconds: 175, toGrams: w, kind: PourKind.press),
          ],
          finishSeconds: 205,
        );
    }
  }
}
