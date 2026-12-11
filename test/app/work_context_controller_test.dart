import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/data/local/app_database.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lets the restore's database reads finish.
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

  test(
    'switching bean or method restores its last grinder and setting',
    () async {
      final grinders = container.read(grinderRepositoryProvider);
      final beans = container.read(beanRepositoryProvider);
      final brews = container.read(brewRepositoryProvider);
      Future<Grinder> grinder(String name) => grinders.save(
        Grinder(id: Grinder.unsaved, name: name, scale: const GrinderScale()),
      );
      final a = await grinder('A');
      final b = await grinder('B');
      final guji = await beans.add(
        const BeanDraft(roastLevel: RoastLevel.light),
      );
      final kenya = await beans.add(
        const BeanDraft(roastLevel: RoastLevel.dark),
      );
      Future<void> brew(int beanId, Grinder g, BrewMethod m, int ticks) =>
          brews.add(
            BrewDraft(
              beanId: beanId,
              grinderId: g.id,
              grindTicks: ticks,
              method: m,
              recipe: EspressoRecipe.standard,
              outcome: BrewOutcome.finished,
            ),
          );
      await brew(guji.id, a, BrewMethod.espresso, 20);
      await brew(kenya.id, b, BrewMethod.espresso, 36);

      final work = container.read(workContextControllerProvider.notifier);
      Future<(int?, int?)> current() async {
        final id = container.read(workContextControllerProvider).grinderId;
        return (id, id == null ? null : (await grinders.byId(id))?.position);
      }

      work.selectBean(guji.id);
      await _settle();
      expect(await current(), (a.id, 20));

      work.selectBean(kenya.id);
      await _settle();
      expect(await current(), (b.id, 36));

      // Nothing brewed with filter yet: grinder and setting stay.
      work.selectMethod(BrewMethod.filter);
      await _settle();
      expect(await current(), (b.id, 36));
    },
  );

  test('a dial turned by hand stays when espresso / filter switch', () async {
    final grinders = container.read(grinderRepositoryProvider);
    final beans = container.read(beanRepositoryProvider);
    final brews = container.read(brewRepositoryProvider);
    final a = await grinders.save(
      const Grinder(id: Grinder.unsaved, name: 'A', scale: GrinderScale()),
    );
    final guji = await beans.add(const BeanDraft(roastLevel: RoastLevel.light));
    for (final (m, ticks) in [
      (BrewMethod.espresso, 20),
      (BrewMethod.filter, 60),
    ]) {
      await brews.add(
        BrewDraft(
          beanId: guji.id,
          grinderId: a.id,
          grindTicks: ticks,
          method: m,
          recipe: EspressoRecipe.standard,
          outcome: BrewOutcome.finished,
        ),
      );
    }
    final work = container.read(workContextControllerProvider.notifier)
      ..selectBean(guji.id);
    await _settle();
    Future<int?> position() async => (await grinders.byId(a.id))?.position;

    // Set by hand in Grind: switching methods leaves it.
    await grinders.setPosition(a.id, 44);
    work
      ..dialed()
      ..selectMethod(BrewMethod.filter);
    await _settle();
    expect(await position(), 44);

    // After a brew the dial is recorded: switching restores again.
    work
      ..brewed(1)
      ..selectMethod(BrewMethod.espresso);
    await _settle();
    expect(await position(), 20);
  });
}
