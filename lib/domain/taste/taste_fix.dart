import 'dart:math' as math;

import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/brew_recipe.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:meta/meta.dart';

/// The one thing to change for the next cup (CLAUDE.md §7, §16.7). One
/// change per shot, small steps.
enum FixAction {
  grindFiner,
  grindCoarser,

  /// Espresso: let more run into the cup.
  longerYield,

  /// Espresso: stop the shot earlier.
  shorterYield,

  /// Filter: a higher ratio (more water per gram).
  moreWater,

  /// Filter: a lower ratio.
  lessWater,

  /// Keep everything: this is the cup.
  sweetSpot,

  /// Espresso channeling: break up clumps, level, tamp flat. Grind stays.
  puckPrep,

  /// Filter channeling: swirl after bloom, pour gently and centred, check
  /// the filter. Grind stays.
  evenBed
  ;

  /// Clicks finer (+1) or coarser (−1) for a grind change, else 0.
  int get finerSteps => switch (this) {
    grindFiner => 1,
    grindCoarser => -1,
    _ => 0,
  };

  bool get changesGrind => finerSteps != 0;
}

/// A secondary hint on the result card, never a second change.
enum FixTip {
  /// Filter, sour: hotter water helps too.
  hotterWater,

  /// Filter, bitter: cooler water helps too.
  coolerWater,

  /// Filter: a coarser grind also makes the cup a little weaker.
  alsoWeaker,

  /// Filter: a finer grind also makes the cup a little stronger.
  alsoStronger,
}

/// What Taste & Fix suggests for a taste.
@immutable
class TasteFix {
  const TasteFix(this.action, {this.tip, this.step = 0});

  /// The fix for [taste] with [method] (espresso: the cheat sheet; filter:
  /// the table approved in §16.7).
  factory TasteFix.of(BrewMethod method, Taste taste) => switch (taste) {
    Channeling() => TasteFix(
      method == BrewMethod.espresso ? FixAction.puckPrep : FixAction.evenBed,
    ),
    CupTaste(:final extraction, :final strength) => switch (method) {
      BrewMethod.espresso => _espressoFix(extraction, strength),
      BrewMethod.filter => _filterFix(extraction, strength),
    },
  };

  final FixAction action;

  final FixTip? tip;

  /// How far a yield or ratio fix goes, in tenths: the yield in decigrams
  /// for espresso (the cheat sheet's ±2–4 g / ±4–6 g, taken from the
  /// middle), the ratio × 10 for filter (±0.5 / ±1). 0 for other fixes.
  final int step;

  /// [recipe]'s yield and ratio after a yield or ratio fix, for the note;
  /// `null` for other fixes. Espresso keeps the dose and moves the yield;
  /// filter keeps the coffee and moves the water (whole grams).
  ({int yieldDg, int ratioX10})? recipeAfter(BrewRecipe recipe) {
    final dose = recipe.doseDg;
    if (step == 0 || dose <= 0) return null;
    switch (action) {
      case FixAction.longerYield || FixAction.shorterYield:
        final y = math.max(recipe.yieldDg + step, 10);
        return (yieldDg: y, ratioX10: (y * 10 / dose).round());
      case FixAction.moreWater || FixAction.lessWater:
        final r = math.max(recipe.ratioX10 + step, 10);
        final waterG = (dose * r / 100).round();
        return (yieldDg: waterG * 10, ratioX10: r);
      case _:
        return null;
    }
  }

  /// Which way the fix moves the numbers on [scale]: −1 towards lower
  /// numbers, +1 towards higher ones, 0 for no grind change. Finer is
  /// lower on most grinders, so "grind finer" usually goes negative.
  int numberDirection(GrinderScale scale) =>
      action.finerSteps * (scale.higherIsFiner ? 1 : -1);

  /// The grind after this fix, from [ticks], moving [stepClicks] clicks per
  /// step. `null` when the fix does not touch the grind.
  int? grindAfter(GrinderScale scale, int ticks, {int stepClicks = 1}) =>
      action.changesGrind
      ? scale.finerTicks(ticks, action.finerSteps * stepClicks)
      : null;

  @override
  bool operator ==(Object other) =>
      other is TasteFix &&
      other.action == action &&
      other.tip == tip &&
      other.step == step;

  @override
  int get hashCode => Object.hash(action, tip, step);

  @override
  String toString() => 'TasteFix(${action.name}, ${tip?.name}, $step)';
}

/// The espresso cheat sheet (CLAUDE.md §7).
TasteFix _espressoFix(Extraction e, Strength s) => switch ((e, s)) {
  (Extraction.sour, Strength.strong) => const TasteFix(
    FixAction.longerYield,
    step: 50,
  ),
  (Extraction.balanced, Strength.strong) => const TasteFix(
    FixAction.longerYield,
    step: 30,
  ),
  (Extraction.bitter, Strength.strong) => const TasteFix(
    FixAction.grindCoarser,
  ),
  (Extraction.sour, Strength.medium) => const TasteFix(FixAction.grindFiner),
  (Extraction.balanced, Strength.medium) => const TasteFix(
    FixAction.sweetSpot,
  ),
  (Extraction.bitter, Strength.medium) => const TasteFix(
    FixAction.grindCoarser,
  ),
  (Extraction.sour, Strength.weak) => const TasteFix(FixAction.grindFiner),
  (Extraction.balanced, Strength.weak) => const TasteFix(
    FixAction.shorterYield,
    step: -30,
  ),
  (Extraction.bitter, Strength.weak) => const TasteFix(
    FixAction.shorterYield,
    step: -50,
  ),
};

/// The filter table approved in §16.7.
TasteFix _filterFix(Extraction e, Strength s) => switch ((e, s)) {
  (Extraction.sour, Strength.strong) => const TasteFix(
    FixAction.moreWater,
    step: 10,
  ),
  (Extraction.balanced, Strength.strong) => const TasteFix(
    FixAction.moreWater,
    step: 5,
  ),
  (Extraction.bitter, Strength.strong) => const TasteFix(
    FixAction.grindCoarser,
    tip: FixTip.alsoWeaker,
  ),
  (Extraction.sour, Strength.medium) => const TasteFix(
    FixAction.grindFiner,
    tip: FixTip.hotterWater,
  ),
  (Extraction.balanced, Strength.medium) => const TasteFix(
    FixAction.sweetSpot,
  ),
  (Extraction.bitter, Strength.medium) => const TasteFix(
    FixAction.grindCoarser,
    tip: FixTip.coolerWater,
  ),
  (Extraction.sour, Strength.weak) => const TasteFix(
    FixAction.grindFiner,
    tip: FixTip.alsoStronger,
  ),
  (Extraction.balanced, Strength.weak) => const TasteFix(
    FixAction.lessWater,
    step: -5,
  ),
  (Extraction.bitter, Strength.weak) => const TasteFix(
    FixAction.lessWater,
    step: -10,
  ),
};
