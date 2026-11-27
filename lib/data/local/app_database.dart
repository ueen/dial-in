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
  TextColumn get imagePath => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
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

@DriftDatabase(tables: [Beans, Grinders, GrindSettings, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e, {this.seedDemoBean = true});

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

  /// Until the Beans workflow lands (Phase 3) a fresh install gets one demo
  /// bean, so Grind (which needs a bean) is usable right away.
  final bool seedDemoBean;

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      if (seedDemoBean) {
        await into(beans).insert(
          BeansCompanion.insert(
            title: const Value('Demo · Ethiopia Guji'),
            roastLevel: RoastLevel.mediumLight,
            createdAt: DateTime.now(),
          ),
        );
      }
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
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
