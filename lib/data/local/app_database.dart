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
  IntColumn get fixStepClicks => integer().withDefault(const Constant(1))();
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
  IntColumn get clicks => integer()();
  DateTimeColumn get savedAt => dateTime()();
}

@DataClassName('SettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(
  tables: [Beans, BeanPhotos, Grinders, GrindSettings, AppSettings],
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
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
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
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
