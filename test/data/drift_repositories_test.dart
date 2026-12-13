import 'dart:typed_data';

import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/data/local/app_database.dart';
import 'package:dial_in/data/local/drift_repositories.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/brew/seed_recipes.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/domain/session/work_context.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/domain/taste/taste_round.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('a fresh database has no beans', () async {
    expect(await DriftBeanRepository(db).watchAll().first, isEmpty);
  });

  test('beans: add trims the title and lists newest first', () async {
    final repo = DriftBeanRepository(db);
    final a = await repo.add(
      const BeanDraft(roastLevel: RoastLevel.light, title: '  '),
    );
    final b = await repo.add(
      const BeanDraft(roastLevel: RoastLevel.dark, title: ' Kenya '),
    );
    expect(a.title, isNull);
    expect(b.title, 'Kenya');
    expect((await repo.watchAll().first).map((x) => x.id), [b.id, a.id]);
    expect(await repo.byId(a.id), a);
  });

  test('beans: update and delete', () async {
    final repo = DriftBeanRepository(db);
    final grinder = await DriftGrinderRepository(db).save(
      const Grinder(id: Grinder.unsaved, name: 'G', scale: GrinderScale()),
    );
    final b = await repo.add(const BeanDraft(roastLevel: RoastLevel.light));
    await DriftGrindSettingRepository(db).add(
      beanId: b.id,
      grinderId: grinder.id,
      method: BrewMethod.espresso,
      ticks: 4,
    );
    final roasted = DateTime(2026, 11, 20, 9, 15);
    final u = await repo.update(
      b.id,
      BeanDraft(
        roastLevel: RoastLevel.dark,
        title: ' Brazil ',
        roastDate: roasted,
      ),
    );
    expect(u.title, 'Brazil');
    expect(u.roastLevel, RoastLevel.dark);
    expect(u.roastDate, DateTime(2026, 11, 20));
    expect(u.createdAt, b.createdAt);
    expect(await repo.byId(b.id), u);

    await repo.update(b.id, const BeanDraft(roastLevel: RoastLevel.dark));
    expect((await repo.byId(b.id))?.roastDate, isNull);

    await repo.delete(b.id);
    expect(await repo.byId(b.id), isNull);
    expect(await db.select(db.grindSettings).get(), isEmpty);
    await expectLater(
      repo.update(b.id, const BeanDraft(roastLevel: RoastLevel.dark)),
      throwsStateError,
    );
  });

  test(
    'beans: photo set, replaced, removed and deleted with the bean',
    () async {
      final repo = DriftBeanRepository(db);
      final b = await repo.add(const BeanDraft(roastLevel: RoastLevel.medium));
      expect(b.hasPhoto, isFalse);
      expect(await repo.watchPhoto(b.id).first, isNull);

      await repo.setPhoto(b.id, Uint8List.fromList([1, 2, 3]));
      expect((await repo.byId(b.id))?.hasPhoto, isTrue);
      expect(await repo.watchPhoto(b.id).first, [1, 2, 3]);

      await repo.setPhoto(b.id, Uint8List.fromList([4]));
      expect(await repo.watchPhoto(b.id).first, [4]);
      expect(await db.select(db.beanPhotos).get(), hasLength(1));

      await repo.setPhoto(b.id, null);
      expect((await repo.byId(b.id))?.hasPhoto, isFalse);
      expect(await repo.watchPhoto(b.id).first, isNull);

      await repo.setPhoto(b.id, Uint8List.fromList([5]));
      await repo.delete(b.id);
      expect(await db.select(db.beanPhotos).get(), isEmpty);
    },
  );

  group('grinders', () {
    const scale = GrinderScale();

    test('save inserts, then updates, and clamps to the scale', () async {
      final repo = DriftGrinderRepository(db);
      final saved = await repo.save(
        const Grinder(
          id: Grinder.unsaved,
          name: 'Hand',
          scale: scale,
          position: 99999,
        ),
      );
      expect(saved.isSaved, isTrue);
      expect(saved.position, scale.maxTicks);
      expect(saved.scale, scale);

      const finer = GrinderScale(stepsPerNumber: 5);
      await repo.save(saved.copyWith(name: 'Renamed', scale: finer));
      final reread = await repo.byId(saved.id);
      expect(reread?.name, 'Renamed');
      expect(reread?.scale, finer);

      await repo.setPosition(saved.id, -7);
      expect((await repo.byId(saved.id))?.position, -7);
    });

    test('editing the numbers keeps saved settings at their reading', () async {
      final grinders = DriftGrinderRepository(db);
      final settings = DriftGrindSettingRepository(db);
      final g = await grinders.save(
        const Grinder(id: Grinder.unsaved, name: 'G', scale: scale),
      );
      final at21 = GrinderScale.ticksOf(
        scale.clicksOf(const GrindReading(major: 2, minor: 1)),
      );
      await grinders.setPosition(g.id, at21);
      await settings.add(
        beanId: null,
        grinderId: g.id,
        method: BrewMethod.espresso,
        ticks: at21,
      );
      const more = GrinderScale(stepsPerNumber: 6, higherIsFiner: true);
      await grinders.save(g.copyWith(scale: more));

      final reread = await grinders.byId(g.id);
      expect(reread?.scale, more);
      expect(more.formatTicks(reread!.position), '2.1');
      final saved = await settings
          .watchForGrinder(grinderId: g.id, method: BrewMethod.espresso)
          .first;
      expect(more.formatTicks(saved.single.ticks), '2.1');
    });

    test('delete removes the grinder and its saved settings', () async {
      final grinders = DriftGrinderRepository(db);
      final settings = DriftGrindSettingRepository(db);
      final g = await grinders.save(
        const Grinder(id: Grinder.unsaved, name: 'G', scale: scale),
      );
      await settings.add(
        beanId: null,
        grinderId: g.id,
        method: BrewMethod.espresso,
        ticks: 3,
      );
      await grinders.delete(g.id);
      expect(await grinders.watchAll().first, isEmpty);
      final left = await db.select(db.grindSettings).get();
      expect(left, isEmpty);
    });
  });

  test('grind settings: history per bean × grinder × method', () async {
    final bean = await DriftBeanRepository(
      db,
    ).add(const BeanDraft(roastLevel: RoastLevel.medium));
    final g = await DriftGrinderRepository(db).save(
      const Grinder(id: Grinder.unsaved, name: 'G', scale: GrinderScale()),
    );
    final repo = DriftGrindSettingRepository(db);
    Future<void> add(int? beanId, BrewMethod m, int ticks) => repo.add(
      beanId: beanId,
      grinderId: g.id,
      method: m,
      ticks: ticks,
    );
    await add(bean.id, BrewMethod.espresso, 5);
    await add(bean.id, BrewMethod.espresso, 6);
    await add(bean.id, BrewMethod.filter, 20);
    await add(null, BrewMethod.espresso, 9);

    Future<List<int>> history(int? beanId, BrewMethod m) async =>
        (await repo
                .watchHistory(beanId: beanId, grinderId: g.id, method: m)
                .first)
            .map((s) => s.ticks)
            .toList();

    expect(await history(bean.id, BrewMethod.espresso), [6, 5]);
    expect(await history(bean.id, BrewMethod.filter), [20]);
    expect(await history(null, BrewMethod.espresso), [9]);

    final forGrinder = await repo
        .watchForGrinder(grinderId: g.id, method: BrewMethod.espresso)
        .first;
    expect(forGrinder.map((s) => s.ticks), [9, 6, 5], reason: 'any bean');
  });

  test('grind settings: markGood upgrades the last try or adds one', () async {
    final bean = await DriftBeanRepository(
      db,
    ).add(const BeanDraft(roastLevel: RoastLevel.medium));
    final g = await DriftGrinderRepository(db).save(
      const Grinder(id: Grinder.unsaved, name: 'G', scale: GrinderScale()),
    );
    final repo = DriftGrindSettingRepository(db);
    final tryout = await repo.add(
      beanId: bean.id,
      grinderId: g.id,
      method: BrewMethod.espresso,
      ticks: 50,
    );
    expect(tryout.good, isFalse);

    Future<GrindSetting> good(int ticks) => repo.markGood(
      beanId: bean.id,
      grinderId: g.id,
      method: BrewMethod.espresso,
      ticks: ticks,
    );
    final same = await good(50);
    expect(same.id, tryout.id, reason: 'the try at that grind became good');
    expect(same.good, isTrue);
    expect((await good(50)).id, tryout.id, reason: 'no duplicate');

    final moved = await good(60);
    expect(moved.id, isNot(tryout.id));
    final history = await repo
        .watchHistory(
          beanId: bean.id,
          grinderId: g.id,
          method: BrewMethod.espresso,
        )
        .first;
    expect(history.map((s) => (s.ticks, s.good)), [(60, true), (50, true)]);
  });

  test('grind settings: a sweet spot confirms, a grind fix doubts', () async {
    final bean = await DriftBeanRepository(
      db,
    ).add(const BeanDraft(roastLevel: RoastLevel.medium));
    final g = await DriftGrinderRepository(db).save(
      const Grinder(id: Grinder.unsaved, name: 'G', scale: GrinderScale()),
    );
    final repo = DriftGrindSettingRepository(db);
    Future<void> doubt(int ticks) => repo.doubt(
      beanId: bean.id,
      grinderId: g.id,
      method: BrewMethod.espresso,
      ticks: ticks,
    );
    Future<List<GrindSetting>> history() => repo
        .watchHistory(
          beanId: bean.id,
          grinderId: g.id,
          method: BrewMethod.espresso,
        )
        .first;

    final finished = await repo.markGood(
      beanId: bean.id,
      grinderId: g.id,
      method: BrewMethod.espresso,
      ticks: 50,
    );
    expect(finished.confirmed, isFalse, reason: 'Finish alone is a hope');
    await doubt(50);
    expect((await history()).single.good, isFalse);

    final tasted = await repo.confirm(
      beanId: bean.id,
      grinderId: g.id,
      method: BrewMethod.espresso,
      ticks: 50,
    );
    expect(tasted.id, finished.id);
    expect((tasted.good, tasted.confirmed), (true, true));
    await doubt(50);
    expect(
      (await history()).single.good,
      isTrue,
      reason: 'a confirmed sweet spot stays',
    );
  });

  test('brews: latest, good ones and the outcome', () async {
    final bean = await DriftBeanRepository(
      db,
    ).add(const BeanDraft(roastLevel: RoastLevel.medium));
    final g = await DriftGrinderRepository(db).save(
      const Grinder(id: Grinder.unsaved, name: 'G', scale: GrinderScale()),
    );
    final repo = DriftBrewRepository(db);
    Future<Brew> add(BrewOutcome outcome, {int? ticks = 28, int? beanId}) =>
        repo.add(
          BrewDraft(
            beanId: beanId ?? bean.id,
            grinderId: g.id,
            grindTicks: ticks,
            method: BrewMethod.espresso,
            recipe: EspressoRecipe.standard,
            shotTime: const Duration(milliseconds: 28300),
            outcome: outcome,
          ),
        );

    final a = await add(BrewOutcome.finished);
    expect(a.recipe, EspressoRecipe.standard);
    expect(a.shotTime, const Duration(milliseconds: 28300));
    expect(a.isGood, isTrue);
    final b = await add(BrewOutcome.tasting);
    await add(BrewOutcome.finished, ticks: null);

    Stream<List<Brew>> good() => repo.watchGood(
      beanId: bean.id,
      grinderId: g.id,
      method: BrewMethod.espresso,
    );
    expect((await good().first).map((x) => x.id), [a.id]);
    expect(
      (await repo
              .watchLatest(beanId: bean.id, method: BrewMethod.espresso)
              .first)
          ?.id,
      greaterThan(b.id),
    );
    expect(
      await repo.watchLatest(beanId: null, method: BrewMethod.espresso).first,
      isNull,
    );

    final loose = await repo.add(
      const BrewDraft(
        method: BrewMethod.espresso,
        recipe: EspressoRecipe.standard,
        outcome: BrewOutcome.finished,
      ),
    );
    Future<List<int>> history({int? beanId, bool all = false}) async =>
        (await repo
                .watchHistory(
                  beanId: beanId,
                  method: BrewMethod.espresso,
                  limit: 20,
                  allBeans: all,
                )
                .first)
            .map((x) => x.id)
            .toList();
    expect(await history(beanId: bean.id), hasLength(3));
    expect(await history(), [loose.id]);
    expect(await history(beanId: bean.id, all: true), hasLength(4));
    expect((await history(all: true)).first, loose.id);

    await repo.setOutcome(b.id, BrewOutcome.finished);
    expect((await good().first).map((x) => x.id), [b.id, a.id]);
    expect((await repo.watch(b.id).first)?.isGood, isTrue);
  });

  test('brews: a filter brew keeps its whole recipe', () async {
    final repo = DriftBrewRepository(db);
    final recipe = seedRecipes()[1].copyWith(name: 'Mine');
    final brew = await repo.add(
      BrewDraft(
        method: BrewMethod.filter,
        recipe: recipe,
        outcome: BrewOutcome.finished,
        shotTime: const Duration(minutes: 3),
      ),
    );
    expect(brew.filter, recipe);
    expect(brew.espresso, isNull);
    expect(brew.recipe.yieldDg, recipe.waterG * 10);
    final latest = await repo
        .watchLatest(beanId: null, method: BrewMethod.filter)
        .first;
    expect(latest?.filter, recipe);
    expect(latest?.shotTime, const Duration(minutes: 3));
  });

  test('recipes: save, update, list most used first, delete', () async {
    final repo = DriftRecipeRepository(db);
    final seeded = (await repo.watchAll().first).length;
    final a = await repo.save(seedRecipes()[0].copyWith(name: 'A'));
    final b = await repo.save(seedRecipes()[1].copyWith(name: 'B'));
    expect(await repo.watchAll().first, hasLength(seeded + 2));
    await repo.markUsed(b.id);
    expect((await repo.watchAll().first).first.id, b.id);
    final renamed = a.recipe.copyWith(name: 'Morning V60');
    final updated = await repo.save(renamed, id: a.id);
    expect(updated.id, a.id);
    expect(updated.recipe, renamed);
    final all = await repo.watchAll().first;
    expect(all.singleWhere((r) => r.id == a.id).recipe.name, 'Morning V60');
    // An id that is gone adds a new one instead.
    await repo.delete(a.id);
    final again = await repo.save(renamed, id: a.id);
    expect(again.id, isNot(a.id));
    expect(await repo.watchAll().first, hasLength(seeded + 2));
  });

  test('taste rounds: history per bean × method, gone with the bean', () async {
    final beans = DriftBeanRepository(db);
    final bean = await beans.add(const BeanDraft(roastLevel: RoastLevel.dark));
    final repo = DriftTasteRepository(db);
    final first = await repo.add(
      TasteRoundDraft(
        beanId: bean.id,
        method: BrewMethod.espresso,
        taste: const CupTaste(Extraction.sour, Strength.weak),
        action: FixAction.grindFiner,
        fromTicks: 28,
        toTicks: 24,
      ),
    );
    expect(first.taste, const CupTaste(Extraction.sour, Strength.weak));
    expect((first.fromTicks, first.toTicks), (28, 24));
    final second = await repo.add(
      TasteRoundDraft(
        beanId: bean.id,
        method: BrewMethod.espresso,
        taste: const Channeling(),
        action: FixAction.puckPrep,
      ),
    );
    await repo.add(
      TasteRoundDraft(
        beanId: bean.id,
        method: BrewMethod.filter,
        taste: const CupTaste(Extraction.balanced, Strength.medium),
        action: FixAction.sweetSpot,
      ),
    );
    await repo.add(
      const TasteRoundDraft(
        method: BrewMethod.espresso,
        taste: CupTaste(Extraction.bitter, Strength.medium),
        action: FixAction.grindCoarser,
      ),
    );

    Stream<List<TasteRound>> history(int? beanId) =>
        repo.watchHistory(beanId: beanId, method: BrewMethod.espresso);
    expect((await history(bean.id).first).map((r) => r.id), [
      second.id,
      first.id,
    ]);
    expect(await history(null).first, hasLength(1));
    expect(
      await repo
          .watchHistory(
            beanId: bean.id,
            method: BrewMethod.espresso,
            allBeans: true,
          )
          .first,
      hasLength(3),
      reason: 'all beans: this bean and no bean, espresso only',
    );

    await beans.delete(bean.id);
    expect(await history(bean.id).first, isEmpty);
    expect(
      await history(null).first,
      hasLength(1),
      reason: "a deleted bean's rounds do not become rounds without beans",
    );
  });

  test('settings + work context round trip', () async {
    final settings = DriftSettingsRepository(db);
    expect(await loadWorkContext(settings), const WorkContext());

    await settings.write('k', 'v1');
    await settings.write('k', 'v2');
    expect(await settings.read('k'), 'v2');
    await settings.write('k', null);
    expect(await settings.read('k'), isNull);

    await settings.write('work_context', 'not json');
    expect(await loadWorkContext(settings), const WorkContext());

    const ctx = WorkContext(
      beanId: 3,
      grinderId: 1,
      method: BrewMethod.filter,
    );
    await settings.write(
      'work_context',
      '{"beanId":3,"grinderId":1,"method":"filter"}',
    );
    expect(await loadWorkContext(settings), ctx);
  });

  test('empty bags sort below the active beans', () async {
    final beans = DriftBeanRepository(db);
    final first = await beans.add(
      const BeanDraft(title: 'First', roastLevel: RoastLevel.light),
    );
    await beans.add(
      const BeanDraft(title: 'Second', roastLevel: RoastLevel.dark),
    );
    await beans.update(
      first.id,
      const BeanDraft(
        title: 'First',
        roastLevel: RoastLevel.light,
        empty: true,
      ),
    );
    final all = await beans.watchAll().first;
    expect(all.map((b) => (b.title, b.empty)), [
      ('Second', false),
      ('First', true),
    ]);
  });
}
