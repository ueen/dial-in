import 'package:dial_in/data/local/app_database.dart';
import 'package:dial_in/data/local/drift_repositories.dart';
import 'package:dial_in/data/local/retired_seeds.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/recipe_codec.dart';
import 'package:dial_in/domain/brew/seed_recipes.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('v3 → v9 keeps beans and grinders, settings move to ticks', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw
            ..execute('''
              CREATE TABLE beans (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                title TEXT NULL,
                roast_level TEXT NOT NULL,
                roast_date INTEGER NULL,
                image_path TEXT NULL,
                created_at INTEGER NOT NULL
              )''')
            ..execute(
              'INSERT INTO beans (title, roast_level, created_at) '
              "VALUES ('Demo · Ethiopia Guji', 'mediumLight', 1795000000)",
            )
            ..execute('''
              CREATE TABLE grinders (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                first_number INTEGER NOT NULL,
                last_number INTEGER NOT NULL,
                steps_per_number INTEGER NOT NULL,
                higher_is_finer INTEGER NOT NULL DEFAULT 0,
                fix_step_clicks INTEGER NOT NULL DEFAULT 1,
                position INTEGER NOT NULL DEFAULT 0,
                created_at INTEGER NOT NULL
              )''')
            ..execute(
              'INSERT INTO grinders (name, first_number, last_number, '
              'steps_per_number, position, created_at) '
              "VALUES ('Hand', 0, 9, 3, 7, 1795000000)",
            )
            ..execute('''
              CREATE TABLE grind_settings (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                bean_id INTEGER NULL REFERENCES beans (id) ON DELETE CASCADE,
                grinder_id INTEGER NOT NULL
                  REFERENCES grinders (id) ON DELETE CASCADE,
                method TEXT NOT NULL,
                clicks INTEGER NOT NULL,
                saved_at INTEGER NOT NULL
              )''')
            ..execute(
              'INSERT INTO grind_settings '
              '(bean_id, grinder_id, method, clicks, saved_at) '
              "VALUES (1, 1, 'espresso', 7, 1795000000)",
            )
            ..execute('''
              CREATE TABLE app_settings (
                key TEXT NOT NULL PRIMARY KEY,
                value TEXT NOT NULL
              )''')
            ..userVersion = 3;
        },
      ),
    );
    addTearDown(db.close);

    final repo = DriftBeanRepository(db);
    final beans = await repo.watchAll().first;
    expect(beans.single.title, 'Demo · Ethiopia Guji');
    expect(beans.single.roastLevel, RoastLevel.mediumLight);
    expect(beans.single.hasPhoto, isFalse);

    final columns = await db
        .customSelect("SELECT name FROM pragma_table_info('beans')")
        .map((r) => r.read<String>('name'))
        .get();
    expect(columns, isNot(contains('image_path')));
    expect(columns, contains('photo_at'));
    expect(await db.select(db.beanPhotos).get(), isEmpty);

    // Clicks became ticks (4 per click); old settings were not rated.
    final grinder = await DriftGrinderRepository(db).byId(1);
    expect(grinder?.position, 7 * GrinderScale.ticksPerClick);
    expect(grinder?.scale.continuous, isTrue);
    expect(grinder?.scale.formatTicks(grinder.position), '2.1');
    final setting = (await db.select(db.grindSettings).get()).single;
    expect(setting.ticks, 7 * GrinderScale.ticksPerClick);
    expect(setting.good, isFalse);
    expect(await db.select(db.brews).get(), isEmpty);
    expect(await db.select(db.tasteNotes).get(), isEmpty);
    // v10 starts the library with Timer.Coffee's recipes.
    expect(
      await db.select(db.filterRecipes).get(),
      hasLength(seedRecipes().length),
    );
    expect(await db.select(db.brewNotes).get(), isEmpty);
  });

  test('v7 → v9 keeps espresso brews and adds the recipe library', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw
            ..execute('''
              CREATE TABLE beans (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                title TEXT NULL,
                roast_level TEXT NOT NULL,
                roast_date INTEGER NULL,
                photo_at INTEGER NULL,
                created_at INTEGER NOT NULL
              )''')
            ..execute('''
              CREATE TABLE grind_settings (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                bean_id INTEGER NULL,
                grinder_id INTEGER NOT NULL,
                method TEXT NOT NULL,
                ticks INTEGER NOT NULL,
                good INTEGER NOT NULL DEFAULT 0,
                saved_at INTEGER NOT NULL
              )''')
            ..execute('''
              CREATE TABLE brews (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                bean_id INTEGER NULL,
                grinder_id INTEGER NULL,
                method TEXT NOT NULL,
                grind_ticks INTEGER NULL,
                dose_dg INTEGER NOT NULL,
                ratio_x10 INTEGER NOT NULL,
                yield_dg INTEGER NOT NULL,
                shot_millis INTEGER NULL,
                outcome TEXT NULL,
                brewed_at INTEGER NOT NULL
              )''')
            ..execute(
              'INSERT INTO brews (method, dose_dg, ratio_x10, yield_dg, '
              'outcome, brewed_at) '
              "VALUES ('espresso', 180, 20, 360, 'finished', 1795000000)",
            )
            ..userVersion = 7;
        },
      ),
    );
    addTearDown(db.close);

    final brew = await DriftBrewRepository(
      db,
    ).watchLatest(beanId: null, method: BrewMethod.espresso).first;
    expect(brew?.espresso?.yieldDg, 360);
    expect((await db.select(db.brews).getSingle()).recipeCode, isNull);
    expect(
      await DriftRecipeRepository(db).watchAll().first,
      hasLength(seedRecipes().length),
    );
  });

  test('v8 → v9 adds notes for the next brew, per bean × method', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw
            ..execute('''
              CREATE TABLE beans (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                title TEXT NULL,
                roast_level TEXT NOT NULL,
                roast_date INTEGER NULL,
                photo_at INTEGER NULL,
                created_at INTEGER NOT NULL
              )''')
            ..execute(
              'INSERT INTO beans (title, roast_level, created_at) '
              "VALUES ('Guji', 'light', 1795000000)",
            )
            ..execute('''
              CREATE TABLE grind_settings (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                bean_id INTEGER NULL,
                grinder_id INTEGER NOT NULL,
                method TEXT NOT NULL,
                ticks INTEGER NOT NULL,
                good INTEGER NOT NULL DEFAULT 0,
                saved_at INTEGER NOT NULL
              )''')
            ..execute('''
              CREATE TABLE filter_recipes (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                code TEXT NOT NULL,
                updated_at INTEGER NOT NULL
              )''')
            ..userVersion = 8;
        },
      ),
    );
    addTearDown(db.close);

    final notes = DriftBrewNoteRepository(db);
    expect(
      await notes.watch(beanId: 1, method: BrewMethod.espresso).first,
      isNull,
    );
    await notes.write(beanId: 1, method: BrewMethod.espresso, note: ' Finer ');
    await notes.write(beanId: 1, method: BrewMethod.espresso, note: 'Coarser');
    expect(
      await notes.watch(beanId: 1, method: BrewMethod.espresso).first,
      'Coarser',
    );
    expect(
      await notes.watch(beanId: 1, method: BrewMethod.filter).first,
      isNull,
    );
    await notes.write(beanId: 1, method: BrewMethod.espresso, note: '  ');
    expect(await db.select(db.brewNotes).get(), isEmpty);
  });

  test("v11 → v12 plans grinds and keeps only Hoffmann's seeds", () async {
    final retired = seedRecipes().first.copyWith(name: retiredSeedNames.first);
    final mine = seedRecipes().first.copyWith(name: 'My V60');
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw
            ..execute('''
              CREATE TABLE grind_settings (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                bean_id INTEGER NULL,
                grinder_id INTEGER NOT NULL,
                method TEXT NOT NULL,
                ticks INTEGER NOT NULL,
                good INTEGER NOT NULL DEFAULT 0,
                saved_at INTEGER NOT NULL
              )''')
            ..execute(
              'INSERT INTO grind_settings '
              '(grinder_id, method, ticks, saved_at) '
              "VALUES (1, 'espresso', 40, 1795000000)",
            )
            ..execute('''
              CREATE TABLE filter_recipes (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                code TEXT NOT NULL,
                updated_at INTEGER NOT NULL,
                uses INTEGER NOT NULL DEFAULT 0,
                last_used_at INTEGER NULL
              )''');
          for (final r in [retired, mine]) {
            raw.execute(
              'INSERT INTO filter_recipes (code, updated_at) VALUES (?, 1)',
              [RecipeCodec.encode(r)],
            );
          }
          raw.userVersion = 11;
        },
      ),
    );
    addTearDown(db.close);

    final setting = (await db.select(db.grindSettings).get()).single;
    expect(setting.planned, isFalse);
    final names = [
      for (final r in await db.select(db.filterRecipes).get())
        RecipeCodec.decode(r.code)?.name,
    ];
    expect(names, ['My V60']);
  });

  test('v12 → v13 confirms the grinds a sweet spot was tasted at', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw
            ..execute('''
              CREATE TABLE grind_settings (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                bean_id INTEGER NULL,
                grinder_id INTEGER NOT NULL,
                method TEXT NOT NULL,
                ticks INTEGER NOT NULL,
                good INTEGER NOT NULL DEFAULT 0,
                planned INTEGER NOT NULL DEFAULT 0,
                saved_at INTEGER NOT NULL
              )''')
            ..execute('''
              CREATE TABLE taste_notes (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                brew_id INTEGER NULL,
                bean_id INTEGER NULL,
                grinder_id INTEGER NULL,
                method TEXT NOT NULL,
                taste TEXT NOT NULL,
                action TEXT NOT NULL,
                from_ticks INTEGER NULL,
                to_ticks INTEGER NULL,
                tasted_at INTEGER NOT NULL
              )''')
            ..execute(
              'INSERT INTO grind_settings '
              '(bean_id, grinder_id, method, ticks, good, saved_at) VALUES '
              "(1, 1, 'espresso', 40, 1, 1795000000), "
              "(1, 1, 'espresso', 44, 1, 1795000100)",
            )
            ..execute(
              'INSERT INTO taste_notes (bean_id, grinder_id, method, taste, '
              'action, from_ticks, tasted_at) VALUES '
              "(1, 1, 'espresso', 'balancedSilky', 'sweetSpot', 40, "
              '1795000050)',
            )
            ..userVersion = 12;
        },
      ),
    );
    addTearDown(db.close);

    final settings = await (db.select(
      db.grindSettings,
    )..orderBy([(t) => OrderingTerm.asc(t.ticks)])).get();
    expect(settings.map((s) => (s.ticks, s.confirmed)), [
      (40, true),
      (44, false),
    ]);
  });
}
