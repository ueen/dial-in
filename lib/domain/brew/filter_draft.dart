import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/pour_guide.dart';
import 'package:dial_in/domain/brew/shot_timer.dart';
import 'package:meta/meta.dart';

/// The filter brew being prepared in Brew: the picked recipe with the
/// coffee and water set for this brew, and the guide's clock
/// (CLAUDE.md §6.2, round 11).
@immutable
class FilterDraft {
  const FilterDraft({
    this.recipe,
    this.savedId,
    this.linked = false,
    this.timer = ShotTimer.idle,
    this.ended = false,
  });

  /// `null` until a recipe is picked: Brew shows the list.
  final FilterRecipe? recipe;

  /// The library recipe it came from; `null` for an imported one.
  final int? savedId;

  /// Coffee and water are chained: changing one scales the other.
  final bool linked;

  /// The guide's clock: pausing stops it, the time is kept.
  final ShotTimer timer;

  /// The brew was ended before the last step was over.
  final bool ended;

  /// Where the guide is at [now]: done once [ended]. Needs a [recipe].
  GuideState guide(DateTime now) => ended
      ? GuideState.ended(recipe!, timer.elapsed(now))
      : GuideState.of(recipe!, timer.isIdle ? null : timer.elapsed(now));

  /// [recipe] picked, the clock back at the start.
  FilterDraft picked(FilterRecipe recipe, {int? savedId}) =>
      FilterDraft(recipe: recipe, savedId: savedId, linked: linked);

  /// Back to the list.
  FilterDraft cleared() => FilterDraft(linked: linked);

  FilterDraft withDose(int doseDg) => _with(
    linked ? recipe!.scaledTo(doseDg) : recipe!.withDose(doseDg),
  );

  FilterDraft withWater(int waterG) {
    final r = recipe!;
    if (!linked) return _with(r.withWater(waterG));
    // Chained: the coffee follows the water, then the water is exact.
    final dose = (r.doseDg * waterG / r.waterG).round();
    return _with(r.withWater(waterG).withDose(dose));
  }

  /// The chain link flipped.
  FilterDraft toggledLink() => FilterDraft(
    recipe: recipe,
    savedId: savedId,
    linked: !linked,
    timer: timer,
    ended: ended,
  );

  FilterDraft withTimer(ShotTimer timer, {bool? ended}) => FilterDraft(
    recipe: recipe,
    savedId: savedId,
    linked: linked,
    timer: timer,
    ended: ended ?? this.ended,
  );

  FilterDraft _with(FilterRecipe recipe) => FilterDraft(
    recipe: recipe,
    savedId: savedId,
    linked: linked,
    timer: timer,
    ended: ended,
  );

  @override
  bool operator ==(Object other) =>
      other is FilterDraft &&
      other.recipe == recipe &&
      other.savedId == savedId &&
      other.linked == linked &&
      other.timer == timer &&
      other.ended == ended;

  @override
  int get hashCode => Object.hash(recipe, savedId, linked, timer, ended);
}
