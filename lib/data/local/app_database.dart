import 'package:dial_in/data/local/retired_seeds.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/recipe_codec.dart';
import 'package:dial_in/domain/brew/seed_recipes.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DataClassName('BeanRow')
class Beans extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().nullable()();
  TextColumn get roastLevel => textEnum<RoastLevel>()();
  DateTimeColumn get roastDate => dateTime().nullable()();
  DateTimeColumn get photoAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  /// The bag is used up (v11).
  BoolColumn get empty => boolean().withDefault(const Constant(false))();
}

/// The square label photo of a bean as JPEG bytes, kept apart from [Beans]
/// so listing beans never loads images (ADR 0008).
@DataClassName('BeanPhotoRow')
class BeanPhotos extends Table {
  IntColumn get beanId =>
      integer().references(Beans, #id, onDelete: KeyAction.cascade)();
  BlobColumn get jpeg => blob()();

  @override
  Set<Column<Object>> get primaryKey => {beanId};
}

@DataClassName('GrinderRow')
class Grinders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get firstNumber => integer()();
  IntColumn get lastNumber => integer()();
  IntColumn get stepsPerNumber => integer()();
  BoolColumn get higherIsFiner =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get continuous => boolean().withDefault(const Constant(true))();
  IntColumn get fixStepClicks => integer().withDefault(const Constant(1))();

  /// In ticks (4 per click since v6, 10 in v5).
  IntColumn get position => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('GrindSettingRow')
class GrindSettings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get beanId => integer().nullable().references(
    Beans,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get grinderId =>
      integer().references(Grinders, #id, onDelete: KeyAction.cascade)();
  TextColumn get method => text()();

  /// Ticks, 4 per click since v6 (10 in v5; was `clicks`).
  IntColumn get ticks => integer()();
  BoolColumn get good => boolean().withDefault(const Constant(false))();

  /// Where Taste & Fix says to go next time; wins over older good ones.
  BoolColumn get planned => boolean().withDefault(const Constant(false))();

  /// Good and tasted: a sweet spot in Taste & Fix, not just Finish.
  BoolColumn get confirmed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get savedAt => dateTime()();
}

/// One brew of a brew process (Grind → Brew → Taste). Bean and grinder are
/// kept as `null` when they are deleted, so the record stays.
@DataClassName('BrewRow')
class Brews extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get beanId => integer().nullable().references(
    Beans,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get grinderId => integer().nullable().references(
    Grinders,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get method => text()();
  IntColumn get grindTicks => integer().nullable()();
  IntColumn get doseDg => integer()();
  IntColumn get ratioX10 => integer()();
  IntColumn get yieldDg => integer()();
  IntColumn get shotMillis => integer().nullable()();
  TextColumn get outcome => textEnum<BrewOutcome>().nullable()();
  DateTimeColumn get brewedAt => dateTime()();

  /// The whole filter recipe (pours included) as a `RecipeCodec` payload;
  /// `null` for espresso, whose recipe is the three numbers above.
  TextColumn get recipeCode => text().nullable()();
}

/// The user's filter recipe library. `code` is a `RecipeCodec` payload,
/// the same format a shared link carries.
@DataClassName('FilterRecipeRow')
class FilterRecipes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get code => text()();
  DateTimeColumn get updatedAt => dateTime()();

  /// Brews started with it, and the last one: the most used come first.
  IntColumn get uses => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastUsedAt => dateTime().nullable()();
}

/// One round of Taste & Fix (CLAUDE.md §7). `taste` is `Taste.code`
/// (`sour.strong`, `channeling`), `action` a `FixAction` name. They go
/// with their bean, so they never show up as rounds without beans.
@DataClassName('TasteNoteRow')
class TasteNotes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get brewId => integer().nullable().references(
    Brews,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get beanId => integer().nullable().references(
    Beans,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get grinderId => integer().nullable().references(
    Grinders,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get method => text()();
  TextColumn get taste => text()();
  TextColumn get action => text()();
  IntColumn get fromTicks => integer().nullable()();
  IntColumn get toTicks => integer().nullable()();
  DateTimeColumn get tastedAt => dateTime()();
}

/// A note for the next brew of a bean × method (`BrewMethod` name), left
/// by Taste & Fix and shown on Grind and Brew. One per bean and method;
/// it goes with its bean.
@DataClassName('BrewNoteRow')
class BrewNotes extends Table {
  IntColumn get beanId =>
      integer().references(Beans, #id, onDelete: KeyAction.cascade)();
  TextColumn get method => text()();
  TextColumn get note => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {beanId, method};
}

@DataClassName('SettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Beans,
    BeanPhotos,
    Grinders,
    GrindSettings,
    Brews,
    TasteNotes,
    FilterRecipes,
    BrewNotes,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// The app's on-device database (SQLite; WASM + OPFS/IndexedDB on web).
  factory AppDatabase.open() => AppDatabase(
    driftDatabase(
      name: 'dial_in',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    ),
  );

  @override
  int get schemaVersion => 13;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seedRecipes();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // v2: grinder setup reduced to name + scale; type, turns, negative
        // switch, cap colour and calibration hints are gone. TableMigration
        // is Drift's documented way to drop columns on SQLite.
        // ignore: experimental_member_use
        await m.alterTable(TableMigration(grinders));
      } else if (from < 3) {
        // v3: which way the grinder grinds finer. (v1 → v2 rebuilds the
        // table above, which already includes this column.)
        await m.addColumn(grinders, grinders.higherIsFiner);
      }
      if (from < 4) {
        // v4: bean photos live in their own table (also on web, where there
        // is no file system); the unused image path column goes. The demo
        // bean seeded until v3 stays, it's the user's data now.
        await m.dropColumn(beans, 'image_path');
        await m.addColumn(beans, beans.photoAt);
        await m.createTable(beanPhotos);
      }
      if (from < 5) {
        // v5 (ADR 0010): positions in ticks, 10 per click, so continuous
        // grinders can sit between clicks. Settings can be marked good,
        // and brews are recorded.
        if (from >= 2) await m.addColumn(grinders, grinders.continuous);
        await m.renameColumn(grindSettings, 'clicks', grindSettings.ticks);
        await m.addColumn(grindSettings, grindSettings.good);
        await customStatement('UPDATE grinders SET position = position * 10');
        await customStatement('UPDATE grind_settings SET ticks = ticks * 10');
        await m.createTable(brews);
      }
      if (from < 6) {
        // v6 (ADR 0010): 4 ticks per click instead of 10. Three stops
        // between clicks are enough and make the wheel easier to set; they
        // are kept internally and shown as a trailing dot (`2.1·`).
        for (final (table, column) in [
          ('grinders', 'position'),
          ('grind_settings', 'ticks'),
          ('brews', 'grind_ticks'),
        ]) {
          await customStatement(
            'UPDATE $table SET $column = CAST(ROUND($column * 0.4) AS INTEGER) '
            'WHERE $column IS NOT NULL',
          );
        }
      }
      if (from < 7) {
        // v7: Taste & Fix rounds.
        await m.createTable(tasteNotes);
      }
      if (from < 8) {
        // v8: filter brews keep their whole recipe; a recipe library.
        // (Before v5 the brews table didn't exist; createTable above made
        // it with this column already.)
        if (from >= 5) await m.addColumn(brews, brews.recipeCode);
        await m.createTable(filterRecipes);
      }
      if (from < 9) {
        // v9: a note for the next brew, per bean × method.
        await m.createTable(brewNotes);
      }
      if (from < 10) {
        // v10 (round 11): recipes are Timer.Coffee's steps with durations,
        // counted as they are used; the library starts with its recipes.
        if (from >= 8) {
          await m.addColumn(filterRecipes, filterRecipes.uses);
          await m.addColumn(filterRecipes, filterRecipes.lastUsedAt);
        }
        await _seedRecipes();
      }
      if (from < 11) {
        // v11: a bean can be marked empty.
        await m.addColumn(beans, beans.empty);
      }
      if (from < 12) {
        // v12 (round 13): a taste fix plans the next grind; the library
        // keeps only James Hoffmann's recipes for now (seeded again above
        // when coming from before v10).
        await m.addColumn(grindSettings, grindSettings.planned);
        if (from >= 10) await _retireSeeds();
      }
      if (from < 13) {
        // v13 (round 19): a sweet spot confirms a grind; Finish alone
        // stays good but counts less.
        await m.addColumn(grindSettings, grindSettings.confirmed);
        await confirmSweetSpots();
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Confirms every good grind a sweet spot was tasted at, for data from
  /// before v13 (migrations and older backups).
  Future<void> confirmSweetSpots() async {
    final tasted = await customSelect(
      "SELECT 1 FROM sqlite_master WHERE type = 'table' "
      "AND name = 'taste_notes'",
    ).get();
    if (tasted.isEmpty) return;
    await customStatement('''
    UPDATE grind_settings SET confirmed = 1
    WHERE good = 1 AND EXISTS (
      SELECT 1 FROM taste_notes t
      WHERE t.action = 'sweetSpot'
        AND t.bean_id IS grind_settings.bean_id
        AND t.grinder_id = grind_settings.grinder_id
        AND t.method = grind_settings.method
        AND t.from_ticks = grind_settings.ticks
    )''');
  }

  Future<void> _retireSeeds() async {
    final rows = await select(filterRecipes).get();
    final retired = [
      for (final r in rows)
        if (retiredSeedNames.contains(RecipeCodec.decode(r.code)?.name)) r.id,
    ];
    await (delete(filterRecipes)..where((t) => t.id.isIn(retired))).go();
  }

  /// Puts the recipe library back as it came: own recipes and uses go.
  Future<void> resetRecipes() async {
    await delete(filterRecipes).go();
    await _seedRecipes();
  }

  /// Timer.Coffee's recipes, in the order they are listed before anything
  /// was brewed.
  Future<void> _seedRecipes() async {
    final now = DateTime.now();
    await batch(
      (b) => b.insertAll(filterRecipes, [
        for (final r in seedRecipes())
          FilterRecipesCompanion.insert(
            code: RecipeCodec.encode(r),
            updatedAt: now,
          ),
      ]),
    );
  }
}
