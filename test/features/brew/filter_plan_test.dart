import 'package:dial_in/data/local/app_database.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/brew/filter_plan.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/features/brew/filter_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lets the database reads and streams catch up.
Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 50));

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('plan codes round-trip', () {
    const plan = FilterPlan(doseDg: 165, waterG: 280, linked: true);
    expect(FilterPlan.decode(plan.code), plan);
    expect(FilterPlan.decode('x,1'), isNull);
    expect(FilterPlan.decode(null), isNull);
  });

  test(
    "Taste & Fix's amounts stay with the bean; the library recipe stays",
    () async {
      final recipes = container.read(recipeRepositoryProvider);
      final saved = await recipes.save(
        FilterRecipe(
          name: 'Test V60',
          doseDg: 150,
          waterG: 250,
          steps: const [],
        ),
      );
      const bean = 1;
      const other = 2;
      final filter = filterControllerProvider(bean);
      final otherFilter = filterControllerProvider(other);
      container
        ..listen(filter, (_, _) {})
        ..listen(otherFilter, (_, _) {});
      await _settle();

      final cup = saved.recipe.withWater(300).withDose(180);
      await container.read(filter.notifier).plan(cup, linked: false);
      await _settle();

      // The library recipe is untouched.
      final library = (await recipes.watchAll().first).firstWhere(
        (s) => s.id == saved.id,
      );
      expect((library.recipe.doseDg, library.recipe.waterG), (150, 250));

      // Picking it again for this bean brings the bean's amounts.
      container.read(filter.notifier)
        ..clear()
        ..select(library);
      final picked = container.read(filter);
      expect((picked.recipe!.doseDg, picked.recipe!.waterG), (180, 300));
      expect(picked.linked, isFalse);
      expect(picked.savedId, saved.id);

      // Another bean starts from the recipe as saved.
      container.read(otherFilter.notifier).select(library);
      final fresh = container.read(otherFilter).recipe!;
      expect((fresh.doseDg, fresh.waterG), (150, 250));
    },
  );

  test('edits in Brew stay with the bean until reset', () async {
    final recipes = container.read(recipeRepositoryProvider);
    final saved = await recipes.save(
      FilterRecipe(name: 'Test V60', doseDg: 150, waterG: 250, steps: const []),
    );
    const bean = 1;
    final filter = filterControllerProvider(bean);
    container.listen(filter, (_, _) {});
    await _settle();
    Future<Map<int, FilterPlan>> plans() =>
        container.read(filterPlanRepositoryProvider).watch(beanId: bean).first;

    container.read(filter.notifier)
      ..select(saved)
      ..setWater(300);
    await _settle();
    expect((await plans())[saved.id]?.waterG, 300);

    // Picked again later: the bean's water is back.
    container.read(filter.notifier)
      ..clear()
      ..select(saved);
    expect(container.read(filter).recipe!.waterG, 300);

    // Reset: the recipe's own amounts, nothing remembered.
    container.read(filter.notifier).resetAmounts(saved);
    await _settle();
    expect(container.read(filter).recipe!.waterG, 250);
    expect(await plans(), isEmpty);

    // Edited back to the recipe's amounts by hand: forgotten too.
    container.read(filter.notifier).setWater(260);
    await _settle();
    expect(await plans(), isNotEmpty);
    container.read(filter.notifier).setWater(250);
    await _settle();
    expect(await plans(), isEmpty);
  });
}
