import 'package:dial_in/data/local/app_database.dart';
import 'package:dial_in/data/local/data_reset.dart';
import 'package:dial_in/data/local/drift_repositories.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/brew/seed_recipes.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:drift/drift.dart' show Table, TableInfo;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> count<T extends Table, R>(TableInfo<T, R> t) =>
      db.select(t).get().then((r) => r.length);

  Future<void> fill() async {
    final bean = await DriftBeanRepository(
      db,
    ).add(const BeanDraft(roastLevel: RoastLevel.medium));
    final g = await DriftGrinderRepository(db).save(
      const Grinder(id: Grinder.unsaved, name: 'G', scale: GrinderScale()),
    );
    await DriftBrewRepository(db).add(
      BrewDraft(
        beanId: bean.id,
        grinderId: g.id,
        grindTicks: 28,
        method: BrewMethod.espresso,
        recipe: EspressoRecipe.standard,
        outcome: BrewOutcome.finished,
      ),
    );
    final settings = DriftSettingsRepository(db);
    await settings.write('haptics_on', 'false');
    await settings.write('espressoPlan.${bean.id}', '18|2.0');
    await settings.write('espressoPlan.none', '18|2.0');
  }

  test('beans go with their grinds; brews stay without a bean', () async {
    await fill();
    await DataReset.clear(db, {ResetPart.beans});
    expect(await count(db.beans), 0);
    expect(await count(db.grindSettings), 0);
    expect(await count(db.grinders), 1);
    final brew = await db.select(db.brews).getSingle();
    expect(brew.beanId, isNull);
    expect(
      (await db.select(db.appSettings).get()).map((r) => r.key),
      unorderedEquals(['haptics_on', 'espressoPlan.none']),
    );
  });

  test('grind clears grinders only', () async {
    await fill();
    await DataReset.clear(db, {ResetPart.grind});
    expect(await count(db.grinders), 0);
    expect(await count(db.beans), 1);
    expect((await db.select(db.brews).getSingle()).grinderId, isNull);
  });

  test('everything starts over, switches and library kept', () async {
    await fill();
    await DataReset.clear(db, ResetPart.values.toSet());
    expect(await count(db.beans), 0);
    expect(await count(db.grinders), 0);
    expect(await count(db.brews), 0);
    expect(await count(db.filterRecipes), seedRecipes().length);
    expect(
      (await db.select(db.appSettings).get()).map((r) => r.key),
      ['haptics_on'],
    );
  });
}
