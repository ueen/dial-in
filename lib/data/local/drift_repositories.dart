import 'package:dial_in/data/local/app_database.dart';
import 'package:dial_in/data/repositories/repositories.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/brew_recipe.dart';
import 'package:dial_in/domain/brew/espresso_plan.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/brew/filter_plan.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/recipe_codec.dart';
import 'package:dial_in/domain/brew/saved_recipe.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/domain/taste/taste_round.dart';
import 'package:drift/drift.dart';

class DriftBeanRepository implements BeanRepository {
  DriftBeanRepository(this._db);

  final AppDatabase _db;

  static Bean _toDomain(BeanRow r) => Bean(
    id: r.id,
    title: r.title,
    roastLevel: r.roastLevel,
    roastDate: r.roastDate,
    photoAt: r.photoAt,
    createdAt: r.createdAt,
    empty: r.empty,
  );

  @override
  Stream<List<Bean>> watchAll() =>
      (_db.select(_db.beans)..orderBy([
            (t) => OrderingTerm.asc(t.empty),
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
  Future<Bean> add(BeanDraft bean) async {
    final row = await _db
        .into(_db.beans)
        .insertReturning(
          BeansCompanion.insert(
            title: Value(bean.cleanTitle),
            roastLevel: bean.roastLevel,
            roastDate: Value(bean.cleanRoastDate),
            createdAt: DateTime.now(),
            empty: Value(bean.empty),
          ),
        );
    return _toDomain(row);
  }

  @override
  Future<Bean> update(int id, BeanDraft bean) async {
    final rows = await (_db.update(_db.beans)..where((t) => t.id.equals(id)))
        .writeReturning(
          BeansCompanion(
            title: Value(bean.cleanTitle),
            roastLevel: Value(bean.roastLevel),
            roastDate: Value(bean.cleanRoastDate),
            empty: Value(bean.empty),
          ),
        );
    if (rows.isEmpty) throw StateError('No bean $id');
    return _toDomain(rows.single);
  }

  @override
  Future<void> delete(int id) =>
      (_db.delete(_db.beans)..where((t) => t.id.equals(id))).go();

  @override
  Stream<Uint8List?> watchPhoto(int beanId) =>
      (_db.select(_db.beanPhotos)..where((t) => t.beanId.equals(beanId)))
          .map((r) => r.jpeg)
          .watchSingleOrNull();

  @override
  Future<void> setPhoto(int beanId, Uint8List? jpeg) => _db.transaction(
    () async {
      if (jpeg == null) {
        await (_db.delete(
          _db.beanPhotos,
        )..where((t) => t.beanId.equals(beanId))).go();
      } else {
        await _db
            .into(_db.beanPhotos)
            .insertOnConflictUpdate(
              BeanPhotosCompanion.insert(beanId: Value(beanId), jpeg: jpeg),
            );
      }
      await (_db.update(_db.beans)..where((t) => t.id.equals(beanId))).write(
        BeansCompanion(photoAt: Value(jpeg == null ? null : DateTime.now())),
      );
    },
  );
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
      higherIsFiner: r.higherIsFiner,
      continuous: r.continuous,
    ),
    fixStepClicks: r.fixStepClicks,
    position: r.position,
  );

  static GrindersCompanion _toCompanion(Grinder g) => GrindersCompanion(
    name: Value(g.name),
    firstNumber: Value(g.scale.firstNumber),
    lastNumber: Value(g.scale.lastNumber),
    stepsPerNumber: Value(g.scale.stepsPerNumber),
    higherIsFiner: Value(g.scale.higherIsFiner),
    continuous: Value(g.scale.continuous),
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
    if (!grinder.isSaved) {
      final row = await _db
          .into(_db.grinders)
          .insertReturning(
            _toCompanion(
              grinder.fitToScale(),
            ).copyWith(createdAt: Value(DateTime.now())),
          );
      return _toDomain(row);
    }
    return _db.transaction(() async {
      final old = await byId(grinder.id);
      var g = grinder;
      if (old != null && !old.scale.sameNotation(g.scale)) {
        // The dial's numbers changed: keep every stored setting at the
        // same reading (2.1 stays 2.1), not at the same click count.
        g = g.copyWith(
          position: old.scale.remapTicksTo(old.position, g.scale),
        );
        final settings = await (_db.select(
          _db.grindSettings,
        )..where((t) => t.grinderId.equals(g.id))).get();
        for (final s in settings) {
          await (_db.update(
            _db.grindSettings,
          )..where((t) => t.id.equals(s.id))).write(
            GrindSettingsCompanion(
              ticks: Value(old.scale.remapTicksTo(s.ticks, g.scale)),
            ),
          );
        }
      }
      g = g.fitToScale();
      await (_db.update(
        _db.grinders,
      )..where((t) => t.id.equals(g.id))).write(_toCompanion(g));
      return g;
    });
  }

  @override
  Future<void> setPosition(int grinderId, int ticks) =>
      (_db.update(_db.grinders)..where((t) => t.id.equals(grinderId))).write(
        GrindersCompanion(position: Value(ticks)),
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
    ticks: r.ticks,
    savedAt: r.savedAt,
    good: r.good,
    planned: r.planned,
    confirmed: r.confirmed,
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
    BrewMethod? method,
    int limit = 200,
  }) {
    final q = _db.select(_db.grindSettings)
      ..where(
        (t) =>
            t.grinderId.equals(grinderId) &
            (method == null
                ? const Constant(true)
                : t.method.equals(method.name)),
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
    required int ticks,
    bool good = false,
    bool planned = false,
    bool confirmed = false,
  }) async {
    final row = await _db
        .into(_db.grindSettings)
        .insertReturning(
          GrindSettingsCompanion.insert(
            beanId: Value(beanId),
            grinderId: grinderId,
            method: method.name,
            ticks: ticks,
            good: Value(good),
            planned: Value(planned),
            confirmed: Value(confirmed),
            savedAt: DateTime.now(),
          ),
        );
    return _toDomain(row);
  }

  @override
  Future<GrindSetting> markGood({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    required int ticks,
  }) => _record(
    beanId: beanId,
    grinderId: grinderId,
    method: method,
    ticks: ticks,
    good: true,
  );

  @override
  Future<GrindSetting> confirm({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    required int ticks,
  }) => _record(
    beanId: beanId,
    grinderId: grinderId,
    method: method,
    ticks: ticks,
    good: true,
    confirmed: true,
  );

  @override
  Future<void> doubt({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    required int ticks,
  }) => _db.transaction(() async {
    final row =
        await (_db.select(_db.grindSettings)
              ..where(
                (t) =>
                    (beanId == null
                        ? t.beanId.isNull()
                        : t.beanId.equals(beanId)) &
                    t.grinderId.equals(grinderId) &
                    t.method.equals(method.name) &
                    t.ticks.equals(ticks),
              )
              ..orderBy([
                (t) => OrderingTerm.desc(t.savedAt),
                (t) => OrderingTerm.desc(t.id),
              ])
              ..limit(1))
            .getSingleOrNull();
    if (row == null || !row.good || row.confirmed) return;
    await (_db.update(_db.grindSettings)..where((t) => t.id.equals(row.id)))
        .write(const GrindSettingsCompanion(good: Value(false)));
  });

  @override
  Future<GrindSetting> plan({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    required int ticks,
  }) => _record(
    beanId: beanId,
    grinderId: grinderId,
    method: method,
    ticks: ticks,
    planned: true,
  );

  @override
  Future<GrindSetting> logTry({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    required int ticks,
  }) => _record(
    beanId: beanId,
    grinderId: grinderId,
    method: method,
    ticks: ticks,
  );

  /// Reuses the newest setting when it is at [ticks] (marking it good or
  /// planned), else adds one.
  Future<GrindSetting> _record({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    required int ticks,
    bool good = false,
    bool planned = false,
    bool confirmed = false,
  }) => _db.transaction(() async {
    final newest = await watchHistory(
      beanId: beanId,
      grinderId: grinderId,
      method: method,
      limit: 1,
    ).first;
    final last = newest.firstOrNull;
    if (last != null && last.ticks == ticks) {
      final next = last.copyWith(
        good: last.good || good,
        planned: last.planned || planned,
        confirmed: last.confirmed || confirmed,
      );
      if (next == last) return last;
      await (_db.update(
        _db.grindSettings,
      )..where((t) => t.id.equals(last.id))).write(
        GrindSettingsCompanion(
          good: Value(next.good),
          planned: Value(next.planned),
          confirmed: Value(next.confirmed),
        ),
      );
      return next;
    }
    return add(
      beanId: beanId,
      grinderId: grinderId,
      method: method,
      ticks: ticks,
      good: good,
      planned: planned,
      confirmed: confirmed,
    );
  });
}

class DriftBrewRepository implements BrewRepository {
  DriftBrewRepository(this._db);

  final AppDatabase _db;

  static Brew _toDomain(BrewRow r) => Brew(
    id: r.id,
    beanId: r.beanId,
    grinderId: r.grinderId,
    method: BrewMethod.values.byName(r.method),
    grindTicks: r.grindTicks,
    recipe: _recipe(r),
    shotTime: r.shotMillis == null
        ? null
        : Duration(milliseconds: r.shotMillis!),
    outcome: r.outcome,
    brewedAt: r.brewedAt,
  );

  static BrewRecipe _recipe(BrewRow r) {
    if (r.method != BrewMethod.filter.name) {
      return EspressoRecipe.exact(r.doseDg, r.ratioX10, r.yieldDg);
    }
    final code = r.recipeCode;
    final decoded = code == null ? null : RecipeCodec.decode(code);
    return decoded ??
        FilterRecipe(
          doseDg: r.doseDg,
          waterG: r.yieldDg ~/ 10,
          steps: [
            RecipeStep('Pour', 60, toGrams: r.yieldDg ~/ 10),
          ],
        );
  }

  static List<OrderingTerm Function($BrewsTable)> get _newestFirst => [
    (t) => OrderingTerm.desc(t.brewedAt),
    (t) => OrderingTerm.desc(t.id),
  ];

  @override
  Future<Brew> add(BrewDraft brew) async {
    final row = await _db
        .into(_db.brews)
        .insertReturning(
          BrewsCompanion.insert(
            beanId: Value(brew.beanId),
            grinderId: Value(brew.grinderId),
            method: brew.method.name,
            grindTicks: Value(brew.grindTicks),
            doseDg: brew.recipe.doseDg,
            ratioX10: brew.recipe.ratioX10,
            yieldDg: brew.recipe.yieldDg,
            recipeCode: Value(switch (brew.recipe) {
              final FilterRecipe r => RecipeCodec.encode(r),
              _ => null,
            }),
            shotMillis: Value(brew.shotTime?.inMilliseconds),
            outcome: Value(brew.outcome),
            brewedAt: DateTime.now(),
          ),
        );
    return _toDomain(row);
  }

  @override
  Stream<Brew?> watch(int id) => (_db.select(
    _db.brews,
  )..where((t) => t.id.equals(id))).map(_toDomain).watchSingleOrNull();

  @override
  Stream<Brew?> watchLatest({
    required int? beanId,
    required BrewMethod method,
  }) =>
      (_db.select(_db.brews)
            ..where(
              (t) =>
                  t.method.equals(method.name) &
                  (beanId == null
                      ? t.beanId.isNull()
                      : t.beanId.equals(beanId)),
            )
            ..orderBy(_newestFirst)
            ..limit(1))
          .map(_toDomain)
          .watchSingleOrNull();

  @override
  Stream<List<Brew>> watchGood({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    int limit = 20,
  }) =>
      (_db.select(_db.brews)
            ..where(
              (t) =>
                  t.grinderId.equals(grinderId) &
                  t.method.equals(method.name) &
                  t.outcome.equalsValue(BrewOutcome.finished) &
                  t.grindTicks.isNotNull() &
                  (beanId == null
                      ? t.beanId.isNull()
                      : t.beanId.equals(beanId)),
            )
            ..orderBy(_newestFirst)
            ..limit(limit))
          .map(_toDomain)
          .watch();

  @override
  Stream<List<Brew>> watchHistory({
    required int? beanId,
    required BrewMethod? method,
    int limit = 5,
    bool allBeans = false,
  }) =>
      (_db.select(_db.brews)
            ..where(
              (t) =>
                  (method == null
                      ? const Constant(true)
                      : t.method.equals(method.name)) &
                  (allBeans
                      ? const Constant(true)
                      : beanId == null
                      ? t.beanId.isNull()
                      : t.beanId.equals(beanId)),
            )
            ..orderBy(_newestFirst)
            ..limit(limit))
          .map(_toDomain)
          .watch();

  @override
  Future<void> setOutcome(int id, BrewOutcome outcome) =>
      (_db.update(_db.brews)..where((t) => t.id.equals(id))).write(
        BrewsCompanion(outcome: Value(outcome)),
      );
}

class DriftTasteRepository implements TasteRepository {
  DriftTasteRepository(this._db);

  final AppDatabase _db;

  static TasteRound _toDomain(TasteNoteRow r) => TasteRound(
    id: r.id,
    brewId: r.brewId,
    beanId: r.beanId,
    grinderId: r.grinderId,
    method: BrewMethod.values.byName(r.method),
    taste: Taste.fromCode(r.taste),
    action: FixAction.values.byName(r.action),
    fromTicks: r.fromTicks,
    toTicks: r.toTicks,
    tastedAt: r.tastedAt,
  );

  @override
  Future<TasteRound> add(TasteRoundDraft round) async {
    final row = await _db
        .into(_db.tasteNotes)
        .insertReturning(
          TasteNotesCompanion.insert(
            brewId: Value(round.brewId),
            beanId: Value(round.beanId),
            grinderId: Value(round.grinderId),
            method: round.method.name,
            taste: round.taste.code,
            action: round.action.name,
            fromTicks: Value(round.fromTicks),
            toTicks: Value(round.toTicks),
            tastedAt: DateTime.now(),
          ),
        );
    return _toDomain(row);
  }

  @override
  Stream<List<TasteRound>> watchHistory({
    required int? beanId,
    required BrewMethod? method,
    int limit = 12,
    bool allBeans = false,
  }) =>
      (_db.select(_db.tasteNotes)
            ..where(
              (t) =>
                  (method == null
                      ? const Constant(true)
                      : t.method.equals(method.name)) &
                  (allBeans
                      ? const Constant(true)
                      : beanId == null
                      ? t.beanId.isNull()
                      : t.beanId.equals(beanId)),
            )
            ..orderBy([
              (t) => OrderingTerm.desc(t.tastedAt),
              (t) => OrderingTerm.desc(t.id),
            ])
            ..limit(limit))
          .map(_toDomain)
          .watch();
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

/// Plans live in the settings table, one row per bean.
class DriftEspressoPlanRepository implements EspressoPlanRepository {
  DriftEspressoPlanRepository(this._db);

  final AppDatabase _db;

  static String _key(int? beanId) => 'espressoPlan.${beanId ?? 'none'}';

  @override
  Stream<EspressoPlan?> watch({required int? beanId}) =>
      (_db.select(_db.appSettings)..where((t) => t.key.equals(_key(beanId))))
          .map((r) => EspressoPlan.decode(r.value))
          .watchSingleOrNull();

  @override
  Future<void> write({required int? beanId, required EspressoPlan plan}) => _db
      .into(_db.appSettings)
      .insertOnConflictUpdate(
        AppSettingsCompanion.insert(key: _key(beanId), value: plan.code),
      );
}

/// Filter plans live in the settings table too, one row per bean × recipe.
class DriftFilterPlanRepository implements FilterPlanRepository {
  DriftFilterPlanRepository(this._db);

  final AppDatabase _db;

  static String _prefix(int? beanId) => 'filterPlan.${beanId ?? 'none'}.';

  @override
  Stream<Map<int, FilterPlan>> watch({required int? beanId}) {
    final prefix = _prefix(beanId);
    return (_db.select(
      _db.appSettings,
    )..where((t) => t.key.like('$prefix%'))).watch().map(
      (rows) => {
        for (final r in rows)
          ?int.tryParse(r.key.substring(prefix.length)): ?FilterPlan.decode(
            r.value,
          ),
      },
    );
  }

  @override
  Future<void> write({
    required int? beanId,
    required int recipeId,
    required FilterPlan plan,
  }) => _db
      .into(_db.appSettings)
      .insertOnConflictUpdate(
        AppSettingsCompanion.insert(
          key: '${_prefix(beanId)}$recipeId',
          value: plan.code,
        ),
      );

  @override
  Future<void> clear({required int? beanId, required int recipeId}) =>
      (_db.delete(
        _db.appSettings,
      )..where((t) => t.key.equals('${_prefix(beanId)}$recipeId'))).go();
}

class DriftRecipeRepository implements RecipeRepository {
  DriftRecipeRepository(this._db);

  final AppDatabase _db;

  static SavedRecipe? _toDomain(FilterRecipeRow r) {
    final recipe = RecipeCodec.decode(r.code);
    return recipe == null
        ? null
        : SavedRecipe(
            id: r.id,
            recipe: recipe,
            updatedAt: r.updatedAt,
            uses: r.uses,
            lastUsedAt: r.lastUsedAt,
          );
  }

  @override
  Stream<List<SavedRecipe>> watchAll() => _db
      .select(_db.filterRecipes)
      .watch()
      .map(
        (rows) => [...rows.map(_toDomain).nonNulls]..sort(SavedRecipe.byUse),
      );

  @override
  Future<void> markUsed(int id) => _db.customUpdate(
    'UPDATE filter_recipes SET uses = uses + 1, last_used_at = ? WHERE id = ?',
    variables: [Variable(DateTime.now()), Variable(id)],
    updates: {_db.filterRecipes},
  );

  @override
  Future<SavedRecipe> save(FilterRecipe recipe, {int? id}) async {
    final row = FilterRecipesCompanion(
      code: Value(RecipeCodec.encode(recipe)),
      updatedAt: Value(DateTime.now()),
    );
    if (id != null) {
      final updated = await (_db.update(
        _db.filterRecipes,
      )..where((t) => t.id.equals(id))).writeReturning(row);
      if (updated.isNotEmpty) return _toDomain(updated.single)!;
    }
    final inserted = await _db.into(_db.filterRecipes).insertReturning(row);
    return _toDomain(inserted)!;
  }

  @override
  Future<void> delete(int id) =>
      (_db.delete(_db.filterRecipes)..where((t) => t.id.equals(id))).go();
}

class DriftBrewNoteRepository implements BrewNoteRepository {
  DriftBrewNoteRepository(this._db);

  final AppDatabase _db;

  /// Notes for brews without a bean live in the settings table: the notes
  /// table is keyed by bean.
  static String _looseKey(BrewMethod method) => 'brewNote.${method.name}';

  @override
  Stream<String?> watch({required int? beanId, required BrewMethod method}) {
    if (beanId == null) {
      return (_db.select(_db.appSettings)
            ..where((t) => t.key.equals(_looseKey(method))))
          .map((r) => r.value)
          .watchSingleOrNull();
    }
    return (_db.select(_db.brewNotes)..where(
          (t) => t.beanId.equals(beanId) & t.method.equals(method.name),
        ))
        .map((r) => r.note)
        .watchSingleOrNull();
  }

  @override
  Future<void> write({
    required int? beanId,
    required BrewMethod method,
    required String? note,
  }) async {
    final text = note?.trim() ?? '';
    if (beanId == null) {
      final key = _looseKey(method);
      if (text.isEmpty) {
        await (_db.delete(
          _db.appSettings,
        )..where((t) => t.key.equals(key))).go();
      } else {
        await _db
            .into(_db.appSettings)
            .insertOnConflictUpdate(
              AppSettingsCompanion.insert(key: key, value: text),
            );
      }
      return;
    }
    if (text.isEmpty) {
      await (_db.delete(_db.brewNotes)..where(
            (t) => t.beanId.equals(beanId) & t.method.equals(method.name),
          ))
          .go();
      return;
    }
    await _db
        .into(_db.brewNotes)
        .insertOnConflictUpdate(
          BrewNotesCompanion.insert(
            beanId: beanId,
            method: method.name,
            note: text,
            updatedAt: DateTime.now(),
          ),
        );
  }
}
