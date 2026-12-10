import 'dart:math' as math;

import 'package:dial_in/domain/brew/brew_recipe.dart';
import 'package:meta/meta.dart';

/// The brewers recipes are sorted by. A recipe's method is one of these
/// keys or whatever the user typed for another brewer.
abstract final class BrewMethods {
  /// Keys as Timer.Coffee writes them, in the order they are listed.
  static const names = {
    'v60': 'V60',
    'kalita': 'Kalita Wave',
    'chemex': 'Chemex',
    'origami': 'Origami',
    'aeropress': 'AeroPress',
    'switch': 'Hario Switch',
    'clever': 'Clever Dripper',
    'frenchpress': 'French press',
    'wilfa': 'Wilfa Svart',
  };

  /// The name to show: `V60` for `v60`, a typed brewer as it is.
  static String label(String method) => names[method] ?? method;

  /// A typed name back to its key when it is a known brewer
  /// (`aeropress` for "AeroPress"), else trimmed as it is.
  static String keyOf(String typed) {
    final t = typed.trim();
    final low = t.toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
    for (final e in names.entries) {
      if (low == e.key || low == e.value.toLowerCase().replaceAll(' ', '')) {
        return e.key;
      }
    }
    return t;
  }

  /// Where [method] goes in a list sorted by brewer: known ones first, in
  /// [names] order, then typed ones by name.
  static int order(String method) {
    final i = names.keys.toList().indexOf(method);
    return i < 0 ? names.length : i;
  }
}

/// One step of a recipe: what to do and how long it takes.
///
/// The text may hold amounts that follow the recipe's coffee and water:
/// `{water}`, `{0.6 water}`, `{coffee}`, `{2 coffee}` (see
/// [FilterRecipe.fill]). [toGrams] is the water in the brewer once the
/// step is done, when the step pours; it draws the staircase.
@immutable
class RecipeStep {
  const RecipeStep(this.text, this.seconds, {this.toGrams});

  final String text;
  final int seconds;
  final int? toGrams;

  bool get pours => toGrams != null;

  RecipeStep copyWith({String? text, int? seconds, int? Function()? toGrams}) =>
      RecipeStep(
        text ?? this.text,
        seconds ?? this.seconds,
        toGrams: toGrams == null ? this.toGrams : toGrams(),
      );

  @override
  bool operator ==(Object other) =>
      other is RecipeStep &&
      other.text == text &&
      other.seconds == seconds &&
      other.toGrams == toGrams;

  @override
  int get hashCode => Object.hash(text, seconds, toGrams);

  @override
  String toString() =>
      'RecipeStep("$text", ${seconds}s${pours ? ' → $toGrams g' : ''})';
}

/// A filter recipe, kept as simple as Timer.Coffee's: a name, the brewer,
/// coffee, water, the water temperature, a preparation and the steps, each
/// with its duration (CLAUDE.md §6.2, round 11).
///
/// Steps run one after the other; the brew is done when the last one is.
/// The water after the pouring steps never goes down and never past the
/// recipe's total.
@immutable
class FilterRecipe implements BrewRecipe {
  factory FilterRecipe({
    required int doseDg,
    required int waterG,
    required List<RecipeStep> steps,
    String name = '',
    String method = 'v60',
    int tempC = 93,
    String prep = '',
  }) {
    final water = waterG.clamp(minWaterG, maxWaterG);
    return FilterRecipe._(
      name: _cut(name, maxName),
      method: _cut(method, maxName).isEmpty ? 'v60' : _cut(method, maxName),
      doseDg: doseDg.clamp(minDoseDg, maxDoseDg),
      waterG: water,
      tempC: tempC.clamp(minTempC, maxTempC),
      prep: _cut(prep, maxPrep),
      steps: List.unmodifiable(_tidy(steps, water)),
    );
  }

  const FilterRecipe._({
    required this.name,
    required this.method,
    required this.doseDg,
    required this.waterG,
    required this.tempC,
    required this.prep,
    required this.steps,
  });

  static const minDoseDg = 50;
  static const maxDoseDg = 1000;
  static const minWaterG = 50;
  static const maxWaterG = 2000;
  static const minTempC = 70;
  static const maxTempC = 100;
  static const maxSteps = 30;
  static const maxStepSeconds = 900;
  static const maxName = 64;
  static const maxText = 300;
  static const maxPrep = 500;

  /// May be empty; then the brewer names it.
  final String name;

  /// A [BrewMethods] key, or a brewer the user typed.
  final String method;
  @override
  final int doseDg;

  /// Total water, in whole grams.
  final int waterG;
  final int tempC;

  /// What to do before the timer starts, e.g. rinse the filter.
  final String prep;
  final List<RecipeStep> steps;

  /// The water, in decigrams, as the common [BrewRecipe] yield.
  @override
  int get yieldDg => waterG * 10;

  /// Water per gram of coffee, × 10, worked out from the two (`1:16.7`):
  /// for the grind guess and the brew log, never stored in the recipe.
  @override
  int get ratioX10 => (waterG * 100 / doseDg).round();

  /// The name to show: its own, or the brewer's.
  String get title => name.isEmpty ? BrewMethods.label(method) : name;

  /// When the brew is done, in seconds.
  int get totalSeconds => steps.fold(0, (sum, s) => sum + s.seconds);

  /// When step [index] starts, in seconds; [totalSeconds] past the end.
  int startOf(int index) {
    var t = 0;
    for (var i = 0; i < index && i < steps.length; i++) {
      t += steps[i].seconds;
    }
    return t;
  }

  /// Water in the brewer after the last pour.
  int get pouredG =>
      steps
          .lastWhere((s) => s.pours, orElse: () => const RecipeStep('', 1))
          .toGrams ??
      0;

  static final _amount = RegExp(r'\{(?:(\d+(?:\.\d+)?) )?(water|coffee)\}');

  /// Whether [text] holds an amount that follows coffee or water.
  static bool hasAmount(String text) => _amount.hasMatch(text);

  /// [text] with its amounts worked out for this coffee and water:
  /// `Pour {0.4 water}g` → `Pour 100g`. Water and multiples of the coffee
  /// are whole grams; the coffee itself keeps its tenth (`16.5`).
  String fill(String text) => text.replaceAllMapped(_amount, (m) {
    final k = double.tryParse(m[1] ?? '') ?? 1;
    if (m[2] == 'water') return '${(k * waterG).round()}';
    if (m[1] == null) {
      return doseDg % 10 == 0 ? '${doseDg ~/ 10}' : '${doseDg / 10}';
    }
    return '${(k * doseDg / 10).round()}';
  });

  static String _cut(String s, int max) {
    final t = s.trim();
    return t.substring(0, math.min(t.length, max));
  }

  static List<RecipeStep> _tidy(List<RecipeStep> steps, int water) {
    var level = 0;
    return [
      for (final s in steps.take(maxSteps))
        RecipeStep(
          _cut(s.text, maxText),
          s.seconds.clamp(1, maxStepSeconds),
          toGrams: s.toGrams == null
              ? null
              : (level = s.toGrams!.clamp(level, water)),
        ),
    ];
  }

  FilterRecipe copyWith({
    String? name,
    String? method,
    int? doseDg,
    int? waterG,
    int? tempC,
    String? prep,
    List<RecipeStep>? steps,
  }) => FilterRecipe(
    name: name ?? this.name,
    method: method ?? this.method,
    doseDg: doseDg ?? this.doseDg,
    waterG: waterG ?? this.waterG,
    tempC: tempC ?? this.tempC,
    prep: prep ?? this.prep,
    steps: steps ?? this.steps,
  );

  /// Coffee edited: the water and the steps stay as they are.
  FilterRecipe withDose(int doseDg) => copyWith(doseDg: doseDg);

  /// Water edited: the pours scale with it, so the steps keep their shape.
  FilterRecipe withWater(int waterG) {
    final w = waterG.clamp(minWaterG, maxWaterG);
    final old = this.waterG;
    return copyWith(
      waterG: w,
      steps: [
        for (final s in steps)
          s.pours
              ? s.copyWith(toGrams: () => (s.toGrams! * w / old).round())
              : s,
      ],
    );
  }

  /// Coffee and water scaled together to [doseDg] (the chain link): the
  /// ratio stays.
  FilterRecipe scaledTo(int doseDg) {
    final d = doseDg.clamp(minDoseDg, maxDoseDg);
    return withWater((waterG * d / this.doseDg).round()).withDose(d);
  }

  @override
  bool operator ==(Object other) =>
      other is FilterRecipe &&
      other.name == name &&
      other.method == method &&
      other.doseDg == doseDg &&
      other.waterG == waterG &&
      other.tempC == tempC &&
      other.prep == prep &&
      _same(other.steps, steps);

  static bool _same(List<RecipeStep> a, List<RecipeStep> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    name,
    method,
    doseDg,
    waterG,
    tempC,
    prep,
    Object.hashAll(steps),
  );

  @override
  String toString() =>
      'FilterRecipe("$name", $method, ${doseDg / 10} g, $waterG g water, '
      '$tempC °C, ${steps.length} steps)';
}
