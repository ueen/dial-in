import 'package:dial_in/data/local/app_database.dart';
import 'package:dial_in/data/repositories/repositories.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:drift/drift.dart';

class DriftBeanRepository implements BeanRepository {
  DriftBeanRepository(this._db);

  final AppDatabase _db;

  static Bean _toDomain(BeanRow r) => Bean(
    id: r.id,
    title: r.title,
    roastLevel: r.roastLevel,
    roastDate: r.roastDate,
    imagePath: r.imagePath,
    createdAt: r.createdAt,
  );

  @override
  Stream<List<Bean>> watchAll() =>
      (_db.select(_db.beans)..orderBy([
            (t) => OrderingTerm.desc(t.createdAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
          .map(_toDomain)
          .watch();

  @override
  Future<Bean?> byId(int id) => (_db.select(
    _db.beans,
  )..where((t) => t.id.equals(id))).map(_toDomain).getSingleOrNull();

  @override
  Future<Bean> add(NewBean bean) async {
    final title = bean.title?.trim();
    final row = await _db
        .into(_db.beans)
        .insertReturning(
          BeansCompanion.insert(
            title: Value(title == null || title.isEmpty ? null : title),
            roastLevel: bean.roastLevel,
            roastDate: Value(bean.roastDate),
            createdAt: DateTime.now(),
          ),
        );
    return _toDomain(row);
  }
}

class DriftGrinderRepository implements GrinderRepository {
  DriftGrinderRepository(this._db);

  final AppDatabase _db;

  static Grinder _toDomain(GrinderRow r) => Grinder(
    id: r.id,
    name: r.name,
    scale: GrinderScale(
      firstNumber: r.firstNumber,
      lastNumber: r.lastNumber,
      stepsPerNumber: r.stepsPerNumber,
    ),
    fixStepClicks: r.fixStepClicks,
    position: r.position,
  );

  static GrindersCompanion _toCompanion(Grinder g) => GrindersCompanion(
    name: Value(g.name),
    firstNumber: Value(g.scale.firstNumber),
    lastNumber: Value(g.scale.lastNumber),
    stepsPerNumber: Value(g.scale.stepsPerNumber),
    fixStepClicks: Value(g.fixStepClicks),
    position: Value(g.position),
  );

  @override
  Stream<List<Grinder>> watchAll() => (_db.select(
    _db.grinders,
  )..orderBy([(t) => OrderingTerm.asc(t.id)])).map(_toDomain).watch();

  @override
  Future<Grinder?> byId(int id) => (_db.select(
    _db.grinders,
  )..where((t) => t.id.equals(id))).map(_toDomain).getSingleOrNull();

  @override
  Future<Grinder> save(Grinder grinder) async {
    final g = grinder.fitToScale();
    if (!g.isSaved) {
      final row = await _db
          .into(_db.grinders)
          .insertReturning(
            _toCompanion(g).copyWith(createdAt: Value(DateTime.now())),
          );
      return _toDomain(row);
    }
    await (_db.update(
      _db.grinders,
    )..where((t) => t.id.equals(g.id))).write(_toCompanion(g));
    return g;
  }

  @override
  Future<void> setPosition(int grinderId, int clicks) =>
      (_db.update(_db.grinders)..where((t) => t.id.equals(grinderId))).write(
        GrindersCompanion(position: Value(clicks)),
      );

  @override
  Future<void> delete(int grinderId) =>
      (_db.delete(_db.grinders)..where((t) => t.id.equals(grinderId))).go();
}

class DriftGrindSettingRepository implements GrindSettingRepository {
  DriftGrindSettingRepository(this._db);

  final AppDatabase _db;

  static GrindSetting _toDomain(GrindSettingRow r) => GrindSetting(
    id: r.id,
    beanId: r.beanId,
    grinderId: r.grinderId,
    method: BrewMethod.values.byName(r.method),
    clicks: r.clicks,
    savedAt: r.savedAt,
  );

  @override
  Stream<List<GrindSetting>> watchHistory({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    int limit = 20,
  }) {
    final q = _db.select(_db.grindSettings)
      ..where(
        (t) =>
            t.grinderId.equals(grinderId) &
            t.method.equals(method.name) &
            (beanId == null ? t.beanId.isNull() : t.beanId.equals(beanId)),
      )
      ..orderBy([
        (t) => OrderingTerm.desc(t.savedAt),
        (t) => OrderingTerm.desc(t.id),
      ])
      ..limit(limit);
    return q.map(_toDomain).watch();
  }

  @override
  Stream<List<GrindSetting>> watchForGrinder({
    required int grinderId,
    required BrewMethod method,
    int limit = 200,
  }) {
    final q = _db.select(_db.grindSettings)
      ..where(
        (t) => t.grinderId.equals(grinderId) & t.method.equals(method.name),
      )
      ..orderBy([
        (t) => OrderingTerm.desc(t.savedAt),
        (t) => OrderingTerm.desc(t.id),
      ])
      ..limit(limit);
    return q.map(_toDomain).watch();
  }

  @override
  Future<GrindSetting> add({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    required int clicks,
  }) async {
    final row = await _db
        .into(_db.grindSettings)
        .insertReturning(
          GrindSettingsCompanion.insert(
            beanId: Value(beanId),
            grinderId: grinderId,
            method: method.name,
            clicks: clicks,
            savedAt: DateTime.now(),
          ),
        );
    return _toDomain(row);
  }
}

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final AppDatabase _db;

  @override
  Future<String?> read(String key) async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  @override
  Future<void> write(String key, String? value) async {
    if (value == null) {
      await (_db.delete(_db.appSettings)..where((t) => t.key.equals(key))).go();
      return;
    }
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(key: key, value: value),
        );
  }
}
