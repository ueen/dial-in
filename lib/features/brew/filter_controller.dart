import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/filter_draft.dart';
import 'package:dial_in/domain/brew/filter_plan.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/saved_recipe.dart';
import 'package:dial_in/domain/brew/shot_timer.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/features/brew/espresso_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'filter_controller.g.dart';

/// The filter brew being prepared for a bean (`null` = without beans).
/// Kept alive, so the picked recipe and a running guide survive leaving
/// Brew; the guide's time comes from its start, so it stays right in the
/// background.
///
/// Starts with no recipe: Brew lists the library until one is picked
/// (CLAUDE.md §6.2, round 11).
@Riverpod(keepAlive: true)
class FilterController extends _$FilterController {
  DateTime Function() get _now => ref.read(clockProvider);

  @override
  FilterDraft build(int? beanId) {
    // Kept loaded, so picking a recipe finds the bean's amounts at once.
    ref
      ..listen(filterPlansProvider(beanId: beanId), (_, _) {})
      ..listen(savedRecipesProvider, (_, _) {});
    return const FilterDraft();
  }

  /// A recipe from the library, with this bean's own coffee and water when
  /// Taste & Fix left some for it, else as saved.
  void select(SavedRecipe saved) {
    final plan = ref.read(filterPlansProvider(beanId: beanId)).value?[saved.id];
    if (plan == null) {
      state = state.picked(saved.recipe, savedId: saved.id);
      return;
    }
    state = FilterDraft(
      recipe: plan.apply(saved.recipe),
      savedId: saved.id,
      linked: plan.linked,
    );
  }

  /// A recipe that is not in the library (e.g. opened from a link).
  void use(FilterRecipe recipe) => state = state.picked(recipe);

  /// Back to the list.
  void clear() => state = state.cleared();

  /// Coffee, water and the link are remembered for this bean and recipe
  /// as they are edited.
  void toggleLink() => _edit(state.toggledLink());

  void setDose(int doseDg) => _edit(state.withDose(doseDg));

  void setWater(int waterG) => _edit(state.withWater(waterG));

  /// Back to the library recipe's own coffee and water; the bean's are
  /// forgotten.
  void resetAmounts(SavedRecipe saved) {
    state = state.picked(saved.recipe, savedId: saved.id);
    ref
        .read(filterPlanRepositoryProvider)
        .clear(beanId: beanId, recipeId: saved.id)
        .ignore();
  }

  void _edit(FilterDraft draft) {
    state = draft;
    final id = draft.savedId;
    final original = ref
        .read(savedRecipesProvider)
        .value
        ?.where((s) => s.id == id)
        .firstOrNull
        ?.recipe;
    if (id == null || original == null) return;
    _remember(draft, recipeId: id, original: original).ignore();
  }

  /// Keeps [draft]'s amounts for this bean × library recipe, or forgets
  /// them when they are the recipe's own again.
  Future<void> _remember(
    FilterDraft draft, {
    required int recipeId,
    required FilterRecipe original,
  }) {
    final r = draft.recipe!;
    final plans = ref.read(filterPlanRepositoryProvider);
    if (r.doseDg == original.doseDg && r.waterG == original.waterG) {
      return plans.clear(beanId: beanId, recipeId: recipeId);
    }
    return plans.write(
      beanId: beanId,
      recipeId: recipeId,
      plan: FilterPlan(
        doseDg: r.doseDg,
        waterG: r.waterG,
        linked: draft.linked,
      ),
    );
  }

  /// The next cup as Taste & Fix suggests it: put in place unless a guide
  /// is running, and its coffee and water remembered for this bean and the
  /// library recipe of the same name. The library recipe itself stays as it
  /// is: it is the template, the amounts are the bean's.
  Future<void> plan(FilterRecipe recipe, {required bool linked}) async {
    final saved = (await ref.read(recipeRepositoryProvider).watchAll().first)
        .where(
          (s) =>
              s.recipe.name == recipe.name && s.recipe.method == recipe.method,
        )
        .firstOrNull;
    if (!ref.mounted) return;
    final draft = FilterDraft(
      recipe: recipe,
      savedId: saved?.id ?? state.savedId,
      linked: linked,
    );
    if (state.timer.isIdle) state = draft;
    if (saved != null) {
      await _remember(draft, recipeId: saved.id, original: saved.recipe);
    }
  }

  /// Starts or resumes the guide; the first start counts as a use.
  void start() {
    final draft = state;
    if (draft.timer.isIdle && draft.savedId != null) {
      ref.read(recipeRepositoryProvider).markUsed(draft.savedId!).ignore();
    }
    state = draft.withTimer(draft.timer.start(_now()));
  }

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
            recipe: draft.recipe!,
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
    ref.read(workContextControllerProvider.notifier).brewed(brew.id);
    state = draft.withTimer(ShotTimer.idle, ended: false);
    return brew;
  }
}
