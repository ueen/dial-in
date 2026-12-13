import 'dart:typed_data';

import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_plan.dart';
import 'package:dial_in/domain/brew/filter_plan.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/saved_recipe.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/taste/taste_round.dart';

// Repository interfaces. Features only depend on these; v1 implements them
// with Drift (lib/data/local), a sync layer can be added next to it later.

abstract interface class BeanRepository {
  /// All beans, newest first; empty bags after the others.
  Stream<List<Bean>> watchAll();

  Future<Bean?> byId(int id);

  Future<Bean> add(BeanDraft bean);

  Future<Bean> update(int id, BeanDraft bean);

  /// Deletes the bean with its photo, saved grind settings and taste
  /// rounds.
  Future<void> delete(int id);

  /// The bean's square label photo (JPEG), `null` without one.
  Stream<Uint8List?> watchPhoto(int beanId);

  /// Sets the photo, or removes it with `null`.
  Future<void> setPhoto(int beanId, Uint8List? jpeg);
}

abstract interface class GrinderRepository {
  /// All grinders in the order they were added.
  Stream<List<Grinder>> watchAll();

  Future<Grinder?> byId(int id);

  /// Inserts an unsaved grinder ([Grinder.unsaved] id) or updates an
  /// existing one. Returns the saved grinder.
  Future<Grinder> save(Grinder grinder);

  /// Stores where the physical dial was left, in ticks. Cheap, called
  /// often.
  Future<void> setPosition(int grinderId, int ticks);

  Future<void> delete(int grinderId);
}

abstract interface class GrindSettingRepository {
  /// Saved settings for this bean × grinder × method, newest first.
  Stream<List<GrindSetting>> watchHistory({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    int limit = 20,
  });

  /// Saved settings on this grinder for every bean, newest first; only one
  /// [method] if given. Suggestions and the dial's marks come from these.
  Stream<List<GrindSetting>> watchForGrinder({
    required int grinderId,
    BrewMethod? method,
    int limit = 200,
  });

  /// Saves a try (or a good setting with [good], a plan with [planned]).
  Future<GrindSetting> add({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    required int ticks,
    bool good = false,
    bool planned = false,
    bool confirmed = false,
  });

  /// Marks [ticks] as good for this bean × grinder × method: the newest
  /// saved setting if it is at [ticks], else a new good one.
  Future<GrindSetting> markGood({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    required int ticks,
  });

  /// Marks [ticks] as good and confirmed (a sweet spot in Taste & Fix),
  /// like [markGood].
  Future<GrindSetting> confirm({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    required int ticks,
  });

  /// Takes back an unconfirmed good mark at [ticks] (the newest saved
  /// setting there): a Finish that Taste & Fix later fixed the grind of.
  Future<void> doubt({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    required int ticks,
  });

  /// Plans [ticks] for the next brew of this bean × grinder × method (a
  /// taste fix): the suggestion goes there.
  Future<GrindSetting> plan({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    required int ticks,
  });

  /// Logs [ticks] as a try for this bean × grinder × method (a brew that
  /// goes to Taste & Fix), unless the newest saved setting is at [ticks].
  Future<GrindSetting> logTry({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    required int ticks,
  });
}

abstract interface class BrewRepository {
  Future<Brew> add(BrewDraft brew);

  Stream<Brew?> watch(int id);

  /// The newest brew for this bean (or without one) × method, to start the
  /// next one from its recipe.
  Stream<Brew?> watchLatest({required int? beanId, required BrewMethod method});

  /// Finished brews for this bean × grinder × method that recorded their
  /// grind, newest first. The grind guess learns from these.
  Stream<List<Brew>> watchGood({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    int limit = 20,
  });

  /// Brews for this bean (or without one) × method, newest first: Brew's
  /// history. [allBeans] lists every bean's brews instead, a `null`
  /// [method] every method's.
  Stream<List<Brew>> watchHistory({
    required int? beanId,
    required BrewMethod? method,
    int limit = 5,
    bool allBeans = false,
  });

  Future<void> setOutcome(int id, BrewOutcome outcome);
}

/// The filter recipe library.
abstract interface class RecipeRepository {
  /// Most used first ([SavedRecipe.byUse]).
  Stream<List<SavedRecipe>> watchAll();

  /// Adds [recipe], or replaces the one with [id].
  Future<SavedRecipe> save(FilterRecipe recipe, {int? id});

  /// A brew was started with recipe [id].
  Future<void> markUsed(int id);

  Future<void> delete(int id);
}

abstract interface class TasteRepository {
  Future<TasteRound> add(TasteRoundDraft round);

  /// Rounds for this bean (or without one) × method, newest first: the
  /// session's history. [allBeans] lists every bean's rounds instead, a
  /// `null` [method] every method's.
  Stream<List<TasteRound>> watchHistory({
    required int? beanId,
    required BrewMethod? method,
    int limit = 12,
    bool allBeans = false,
  });
}

/// The note for the next brew of a bean × method (Taste & Fix leaves it,
/// Brew shows it). A `null` bean is the note for brews without a bean.
abstract interface class BrewNoteRepository {
  /// The note, `null` without one.
  Stream<String?> watch({required int? beanId, required BrewMethod method});

  /// Sets the note; an empty or `null` [note] removes it.
  Future<void> write({
    required int? beanId,
    required BrewMethod method,
    required String? note,
  });
}

/// The espresso recipe remembered per bean (a `null` bean = brews without
/// a bean): the last custom one, or one Taste & Fix saved.
abstract interface class EspressoPlanRepository {
  Stream<EspressoPlan?> watch({required int? beanId});

  Future<void> write({required int? beanId, required EspressoPlan plan});
}

/// A bean's own coffee and water per library recipe (a `null` bean =
/// brews without a bean), keyed by the recipe's id.
abstract interface class FilterPlanRepository {
  Stream<Map<int, FilterPlan>> watch({required int? beanId});

  Future<void> write({
    required int? beanId,
    required int recipeId,
    required FilterPlan plan,
  });

  /// Back to the recipe's own amounts for this bean.
  Future<void> clear({required int? beanId, required int recipeId});
}

/// Small key → value store for app state (current context, preferences).
abstract interface class SettingsRepository {
  Future<String?> read(String key);

  Future<void> write(String key, String? value);
}
