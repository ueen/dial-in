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
/// [allBeans], every method's without a [method].
@riverpod
Stream<List<Brew>> brewHistory(
  Ref ref, {
  required int? beanId,
  required BrewMethod? method,
  bool allBeans = false,
}) => ref
    .watch(brewRepositoryProvider)
    .watchHistory(
      beanId: beanId,
      method: method,
      allBeans: allBeans,
      limit: allBeans || method == null ? 20 : 10,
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

/// Which brews the history lists (CLAUDE.md §21): only the picked bean's
/// (`bean`) and only the brew's method's (`method`). Both chips start on
/// each time the history opens and can be let go while it is open.
typedef HistoryFilter = ({bool bean, bool method});

@riverpod
class HistoryScope extends _$HistoryScope {
  @override
  HistoryFilter build() => (bean: true, method: true);

  // A setter would read as state; the chips call it like an action.
  // ignore: use_setters_to_change_properties
  void set(HistoryFilter filter) => state = filter;
}
