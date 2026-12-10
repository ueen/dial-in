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
/// (`bean`) and only the brew's method's (`method`). Both chips can be let
/// go; remembered across starts.
typedef HistoryFilter = ({bool bean, bool method});

@Riverpod(keepAlive: true)
class HistoryScope extends _$HistoryScope {
  static const _key = 'history_filter';

  /// Before v0.7: only the bean, as an "All beans" toggle.
  static const _oldKey = 'history_all_beans';

  @override
  HistoryFilter build() {
    unawaited(_load());
    return (bean: true, method: true);
  }

  Future<void> _load() async {
    final settings = ref.read(settingsRepositoryProvider);
    final raw = await settings.read(_key);
    final old = raw == null ? await settings.read(_oldKey) : null;
    if (!ref.mounted) return;
    if (raw != null) {
      final off = raw.split(',');
      state = (bean: !off.contains('bean'), method: !off.contains('method'));
    } else if (old == 'true') {
      state = (bean: false, method: true);
    }
  }

  void set(HistoryFilter filter) {
    if (filter == state) return;
    state = filter;
    // Stored as the chips that are off.
    final off = [if (!filter.bean) 'bean', if (!filter.method) 'method'];
    unawaited(ref.read(settingsRepositoryProvider).write(_key, off.join(',')));
  }
}
