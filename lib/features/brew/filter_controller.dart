import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/filter_draft.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/saved_recipe.dart';
import 'package:dial_in/domain/brew/shot_timer.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/features/brew/espresso_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'filter_controller.g.dart';

/// The filter brew being prepared for a bean (`null` = without beans).
/// Kept alive, so the recipe and a running guide survive leaving Brew; the
/// guide's time comes from its start, so it stays right in the background.
///
/// Starts from the bean's last filter brew, or the V60 template for the
/// bean's roast (CLAUDE.md §6.2), until the user edits or picks a recipe.
@Riverpod(keepAlive: true)
class FilterController extends _$FilterController {
  DateTime Function() get _now => ref.read(clockProvider);

  @override
  FilterDraft build(int? beanId) {
    final latest = latestBrewProvider(
      beanId: beanId,
      method: BrewMethod.filter,
    );
    ref.listen(latest, (_, next) {
      final recipe = next.value?.filter;
      if (recipe != null && !state.edited && state.timer.isIdle) {
        state = FilterDraft(recipe: recipe);
      }
    });
    final last = ref.read(latest).value?.filter;
    if (last != null) return FilterDraft(recipe: last);
    final beans = ref.read(beansProvider).value ?? const <Bean>[];
    final roast = beans.where((b) => b.id == beanId).firstOrNull?.roastLevel;
    return FilterDraft(recipe: FilterTemplate.v60OneCup.recipe(roast?.band));
  }

  void setDose(int doseDg) => state = state.withDose(doseDg);

  void setWater(int waterG) => state = state.withWater(waterG);

  /// The recipe was edited (it stays linked to its library entry).
  void edit(FilterRecipe recipe) => state = state.withRecipe(recipe);

  /// A template or an imported recipe.
  void use(FilterRecipe recipe) => state = state.withOtherRecipe(recipe);

  /// A recipe from the library.
  void useSaved(SavedRecipe saved) =>
      state = state.withOtherRecipe(saved.recipe, savedId: saved.id);

  /// Saves the recipe to the library: updates the one it came from, or
  /// adds it.
  Future<SavedRecipe> saveToLibrary({bool asNew = false}) async {
    final draft = state;
    final saved = await ref
        .read(recipeRepositoryProvider)
        .save(draft.recipe, id: asNew ? null : draft.savedId);
    state = state.withRecipe(saved.recipe, savedId: saved.id);
    return saved;
  }

  void start() => state = state.withTimer(state.timer.start(_now()));

  void pause() => state = state.withTimer(state.timer.stop(_now()));

  void reset() => state = state.withTimer(ShotTimer.idle, ended: false);

  /// Ends the brew now: the clock stops and the guide is done.
  void end() => state = state.withTimer(state.timer.stop(_now()), ended: true);

  /// Saves the brew with the grinder's current position (CLAUDE.md §16.5),
  /// like espresso: [BrewOutcome.finished] marks the grind good for these
  /// beans, [BrewOutcome.tasting] hands the brew to Taste & Fix.
  Future<Brew> save(BrewOutcome outcome, {Grinder? grinder}) async {
    final draft = state;
    final now = _now();
    final g = grinder == null
        ? null
        : await ref.read(grinderRepositoryProvider).byId(grinder.id);
    final brew = await ref
        .read(brewRepositoryProvider)
        .add(
          BrewDraft(
            beanId: beanId,
            grinderId: g?.id,
            grindTicks: g?.position,
            method: BrewMethod.filter,
            recipe: draft.recipe,
            shotTime: draft.timer.measured(now),
            outcome: outcome,
          ),
        );
    if (g != null) {
      // Finish: the grind is good. Fix taste: it is a try (Grind itself
      // no longer saves).
      final settings = ref.read(grindSettingRepositoryProvider);
      final record = outcome == BrewOutcome.finished
          ? settings.markGood
          : settings.logTry;
      await record(
        beanId: beanId,
        grinderId: g.id,
        method: BrewMethod.filter,
        ticks: g.position,
      );
    }
    ref.read(workContextControllerProvider.notifier).selectBrew(brew.id);
    state = FilterDraft(
      recipe: draft.recipe,
      edited: draft.edited,
      savedId: draft.savedId,
    );
    return brew;
  }
}
