import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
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

/// Saved settings on one grinder × method for every bean, newest first.
@riverpod
Stream<List<GrindSetting>> grinderHistory(
  Ref ref, {
  required int grinderId,
  required BrewMethod method,
}) => ref
    .watch(grindSettingRepositoryProvider)
    .watchForGrinder(grinderId: grinderId, method: method);
