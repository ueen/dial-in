import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/pour_guide.dart';
import 'package:dial_in/domain/brew/shot_timer.dart';
import 'package:meta/meta.dart';

/// The filter brew being prepared in Brew: the recipe, the guide's clock
/// and which library recipe it came from (CLAUDE.md §6.2).
@immutable
class FilterDraft {
  const FilterDraft({
    required this.recipe,
    this.timer = ShotTimer.idle,
    this.edited = false,
    this.savedId,
    this.ended = false,
  });

  final FilterRecipe recipe;

  /// The guide's clock: pausing stops it, the time is kept.
  final ShotTimer timer;

  /// The user changed or picked the recipe; a loaded brew no longer
  /// replaces it.
  final bool edited;

  /// The library recipe this one came from; saving updates it.
  final int? savedId;

  /// The brew was ended before the guide got to the finish.
  final bool ended;

  /// Where the guide is at [now]: done once [ended].
  GuideState guide(DateTime now) => ended
      ? GuideState.ended(recipe, timer.elapsed(now))
      : GuideState.of(recipe, timer.isIdle ? null : timer.elapsed(now));

  FilterDraft withRecipe(FilterRecipe recipe, {int? savedId}) => FilterDraft(
    recipe: recipe,
    timer: timer,
    edited: true,
    savedId: savedId ?? this.savedId,
  );

  /// A recipe from somewhere else (a template, an import): no library link.
  FilterDraft withOtherRecipe(FilterRecipe recipe, {int? savedId}) =>
      FilterDraft(recipe: recipe, timer: timer, edited: true, savedId: savedId);

  FilterDraft withDose(int doseDg) => withRecipe(recipe.withDose(doseDg));

  FilterDraft withWater(int waterG) => withRecipe(recipe.withWater(waterG));

  FilterDraft withTimer(ShotTimer timer, {bool? ended}) => FilterDraft(
    recipe: recipe,
    timer: timer,
    edited: edited,
    savedId: savedId,
    ended: ended ?? this.ended,
  );

  @override
  bool operator ==(Object other) =>
      other is FilterDraft &&
      other.recipe == recipe &&
      other.timer == timer &&
      other.edited == edited &&
      other.savedId == savedId &&
      other.ended == ended;

  @override
  int get hashCode => Object.hash(recipe, timer, edited, savedId, ended);
}
