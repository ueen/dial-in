import 'dart:async';

import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'selection.g.dart';

/// The bean picked in the work context, or `null` ("without beans", or the
/// picked bean no longer exists).
@riverpod
Bean? selectedBean(Ref ref) {
  final id = ref.watch(workContextControllerProvider).beanId;
  if (id == null) return null;
  final beans = ref.watch(beansProvider).value ?? const <Bean>[];
  return beans.where((b) => b.id == id).firstOrNull;
}

/// The picked grinder, falling back to the first one the user set up.
@riverpod
Grinder? selectedGrinder(Ref ref) {
  final id = ref.watch(workContextControllerProvider).grinderId;
  final grinders = ref.watch(grindersProvider).value ?? const <Grinder>[];
  return grinders.where((g) => g.id == id).firstOrNull ?? grinders.firstOrNull;
}

/// Saved settings for one bean × grinder × method, newest first.
@riverpod
Stream<List<GrindSetting>> grindHistory(
  Ref ref, {
  required int? beanId,
  required int grinderId,
  required BrewMethod method,
}) => ref
    .watch(grindSettingRepositoryProvider)
    .watchHistory(beanId: beanId, grinderId: grinderId, method: method);

/// Saved settings on one grinder for every bean, newest first; one
/// [method] only if given.
@riverpod
Stream<List<GrindSetting>> grinderHistory(
  Ref ref, {
  required int grinderId,
  BrewMethod? method,
}) => ref
    .watch(grindSettingRepositoryProvider)
    .watchForGrinder(grinderId: grinderId, method: method);

/// The brew process handed to Taste & Fix, if any.
@riverpod
Stream<Brew?> currentBrew(Ref ref) {
  final id = ref.watch(workContextControllerProvider).brewId;
  if (id == null) return Stream.value(null);
  return ref.watch(brewRepositoryProvider).watch(id);
}

/// The newest brew for a bean × method, to start the next one from.
@riverpod
Stream<Brew?> latestBrew(
  Ref ref, {
  required int? beanId,
  required BrewMethod method,
}) => ref
    .watch(brewRepositoryProvider)
    .watchLatest(beanId: beanId, method: method);

/// The last brews for a bean × method, newest first; every bean's with
/// [allBeans].
@riverpod
Stream<List<Brew>> brewHistory(
  Ref ref, {
  required int? beanId,
  required BrewMethod method,
  bool allBeans = false,
}) => ref
    .watch(brewRepositoryProvider)
    .watchHistory(
      beanId: beanId,
      method: method,
      allBeans: allBeans,
      limit: allBeans ? 20 : 5,
    );

/// Finished brews that recorded their grind, newest first.
@riverpod
Stream<List<Brew>> goodBrews(
  Ref ref, {
  required int? beanId,
  required int grinderId,
  required BrewMethod method,
}) => ref
    .watch(brewRepositoryProvider)
    .watchGood(beanId: beanId, grinderId: grinderId, method: method);

/// Whether Brew's history lists every bean's brews instead of only the
/// picked bean's (CLAUDE.md §21). Remembered across starts.
@Riverpod(keepAlive: true)
class HistoryAllBeans extends _$HistoryAllBeans {
  static const _key = 'history_all_beans';

  @override
  bool build() {
    unawaited(_load());
    return false;
  }

  Future<void> _load() async {
    final raw = await ref.read(settingsRepositoryProvider).read(_key);
    if (ref.mounted && raw == 'true') state = true;
  }

  void set({required bool allBeans}) {
    if (allBeans == state) return;
    state = allBeans;
    unawaited(ref.read(settingsRepositoryProvider).write(_key, '$allBeans'));
  }
}
