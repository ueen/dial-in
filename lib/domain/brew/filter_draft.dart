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
  });

  final FilterRecipe recipe;

  /// The guide's clock: pausing stops it, the time is kept.
  final ShotTimer timer;

  /// The user changed or picked the recipe; a loaded brew no longer
  /// replaces it.
  final bool edited;

  /// The library recipe this one came from; saving updates it.
  final int? savedId;

  /// Where the guide is at [now].
  GuideState guide(DateTime now) =>
      GuideState.of(recipe, timer.isIdle ? null : timer.elapsed(now));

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

  FilterDraft withRatio(int ratioX10) => withRecipe(recipe.withRatio(ratioX10));

  FilterDraft withTimer(ShotTimer timer) => FilterDraft(
    recipe: recipe,
    timer: timer,
    edited: edited,
    savedId: savedId,
  );

  @override
  bool operator ==(Object other) =>
      other is FilterDraft &&
      other.recipe == recipe &&
      other.timer == timer &&
      other.edited == edited &&
      other.savedId == savedId;

  @override
  int get hashCode => Object.hash(recipe, timer, edited, savedId);
}
