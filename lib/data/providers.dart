import 'dart:typed_data';

import 'package:dial_in/data/local/app_database.dart';
import 'package:dial_in/data/local/drift_repositories.dart';
import 'package:dial_in/data/repositories/repositories.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_plan.dart';
import 'package:dial_in/domain/brew/filter_plan.dart';
import 'package:dial_in/domain/brew/saved_recipe.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'providers.g.dart';

/// The app's single database. Tests override it with an in-memory one.
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
}

@Riverpod(keepAlive: true)
BeanRepository beanRepository(Ref ref) =>
    DriftBeanRepository(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
GrinderRepository grinderRepository(Ref ref) =>
    DriftGrinderRepository(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
GrindSettingRepository grindSettingRepository(Ref ref) =>
    DriftGrindSettingRepository(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
BrewRepository brewRepository(Ref ref) =>
    DriftBrewRepository(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
TasteRepository tasteRepository(Ref ref) =>
    DriftTasteRepository(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
RecipeRepository recipeRepository(Ref ref) =>
    DriftRecipeRepository(ref.watch(appDatabaseProvider));

/// The filter recipe library, most used first.
@Riverpod(keepAlive: true)
Stream<List<SavedRecipe>> savedRecipes(Ref ref) =>
    ref.watch(recipeRepositoryProvider).watchAll();

@Riverpod(keepAlive: true)
BrewNoteRepository brewNoteRepository(Ref ref) =>
    DriftBrewNoteRepository(ref.watch(appDatabaseProvider));

/// The note for the next brew of this bean × method (or of brews without
/// a bean); `null` without a note.
@riverpod
Stream<String?> brewNote(
  Ref ref, {
  required int? beanId,
  required BrewMethod method,
}) {
  return ref
      .watch(brewNoteRepositoryProvider)
      .watch(beanId: beanId, method: method);
}

@Riverpod(keepAlive: true)
EspressoPlanRepository espressoPlanRepository(Ref ref) =>
    DriftEspressoPlanRepository(ref.watch(appDatabaseProvider));

/// The espresso recipe remembered for a bean (`null` = without beans).
@riverpod
Stream<EspressoPlan?> espressoPlan(Ref ref, {required int? beanId}) =>
    ref.watch(espressoPlanRepositoryProvider).watch(beanId: beanId);

@Riverpod(keepAlive: true)
FilterPlanRepository filterPlanRepository(Ref ref) =>
    DriftFilterPlanRepository(ref.watch(appDatabaseProvider));

/// The bean's own coffee and water per library recipe id.
@riverpod
Stream<Map<int, FilterPlan>> filterPlans(Ref ref, {required int? beanId}) =>
    ref.watch(filterPlanRepositoryProvider).watch(beanId: beanId);

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) =>
    DriftSettingsRepository(ref.watch(appDatabaseProvider));

/// All beans, newest first.
@Riverpod(keepAlive: true)
Stream<List<Bean>> beans(Ref ref) =>
    ref.watch(beanRepositoryProvider).watchAll();

/// All grinders in the order they were added.
@Riverpod(keepAlive: true)
Stream<List<Grinder>> grinders(Ref ref) =>
    ref.watch(grinderRepositoryProvider).watchAll();

/// A bean's square label photo (JPEG bytes), `null` without one.
@riverpod
Stream<Uint8List?> beanPhoto(Ref ref, int beanId) =>
    ref.watch(beanRepositoryProvider).watchPhoto(beanId);
