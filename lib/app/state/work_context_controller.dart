import 'dart:async';
import 'dart:convert';

import 'package:dial_in/data/providers.dart';
import 'package:dial_in/data/repositories/repositories.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/session/work_context.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'work_context_controller.g.dart';

const _key = 'work_context';

/// Reads the persisted context, so the app starts where the user left off.
Future<WorkContext> loadWorkContext(SettingsRepository settings) async {
  final raw = await settings.read(_key);
  if (raw == null) return const WorkContext();
  try {
    return WorkContext.fromJson(jsonDecode(raw) as Map<String, Object?>);
  } on Object {
    return const WorkContext();
  }
}

/// The context loaded at start-up; `main()` overrides it.
@Riverpod(keepAlive: true)
WorkContext initialWorkContext(Ref ref) => const WorkContext();

/// The shared bean / grinder / method selection. Every change is persisted.
@Riverpod(keepAlive: true)
class WorkContextController extends _$WorkContextController {
  @override
  WorkContext build() => ref.watch(initialWorkContextProvider);

  void selectBean(int? beanId) => _set(state.copyWith(beanId: () => beanId));

  void selectGrinder(int? grinderId) =>
      _set(state.copyWith(grinderId: () => grinderId));

  void selectMethod(BrewMethod method) => _set(state.copyWith(method: method));

  /// The brew process Taste & Fix works on; `null` clears it.
  void selectBrew(int? brewId) => _set(state.copyWith(brewId: () => brewId));

  void _set(WorkContext next) {
    if (next == state) return;
    state = next;
    unawaited(
      ref
          .read(settingsRepositoryProvider)
          .write(_key, jsonEncode(next.toJson())),
    );
  }
}
