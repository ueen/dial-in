import 'package:dial_in/domain/brew/brew_method.dart';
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

/// How big a yield or ratio step is. Espresso yield: small = 2–4 g,
/// big = 4–6 g. Filter ratio: small = 0.5, big = 1.
enum FixSize { small, big }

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
  const TasteFix(this.action, {this.size, this.tip});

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

  /// For yield (espresso) and ratio (filter) changes.
  final FixSize? size;
  final FixTip? tip;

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
      other.size == size &&
      other.tip == tip;

  @override
  int get hashCode => Object.hash(action, size, tip);

  @override
  String toString() => 'TasteFix(${action.name}, ${size?.name}, ${tip?.name})';
}

/// The espresso cheat sheet (CLAUDE.md §7).
TasteFix _espressoFix(Extraction e, Strength s) => switch ((e, s)) {
  (Extraction.sour, Strength.strong) => const TasteFix(
    FixAction.longerYield,
    size: FixSize.big,
  ),
  (Extraction.balanced, Strength.strong) => const TasteFix(
    FixAction.longerYield,
    size: FixSize.small,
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
    size: FixSize.small,
  ),
  (Extraction.bitter, Strength.weak) => const TasteFix(
    FixAction.shorterYield,
    size: FixSize.big,
  ),
};

/// The filter table approved in §16.7.
TasteFix _filterFix(Extraction e, Strength s) => switch ((e, s)) {
  (Extraction.sour, Strength.strong) => const TasteFix(
    FixAction.moreWater,
    size: FixSize.big,
  ),
  (Extraction.balanced, Strength.strong) => const TasteFix(
    FixAction.moreWater,
    size: FixSize.small,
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
    size: FixSize.small,
  ),
  (Extraction.bitter, Strength.weak) => const TasteFix(
    FixAction.lessWater,
    size: FixSize.big,
  ),
};
