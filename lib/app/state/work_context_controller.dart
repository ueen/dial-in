import 'dart:async';
import 'dart:convert';

import 'package:dial_in/data/providers.dart';
import 'package:dial_in/data/repositories/repositories.dart';
import 'package:dial_in/domain/brew/brew.dart';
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

  /// Whether the dial was turned by hand since the last bean pick or
  /// brew: then espresso / filter leave it where the user put it.
  bool _dialed = false;

  /// Picks [beanId]; its last grinder and grind come back with it.
  void selectBean(int? beanId) {
    if (_set(state.copyWith(beanId: () => beanId))) {
      _dialed = false;
      unawaited(_restoreGrind());
    }
  }

  /// The user turned the dial (Grind): a method switch keeps that grind.
  void dialed() => _dialed = true;

  void selectGrinder(int? grinderId) =>
      _set(state.copyWith(grinderId: () => grinderId));

  /// Picks [method]; its last grinder and grind for the bean come back,
  /// unless the dial was just set by hand.
  void selectMethod(BrewMethod method) {
    if (_set(state.copyWith(method: method)) && !_dialed) {
      unawaited(_restoreGrind());
    }
  }

  /// The brew process Taste & Fix works on; `null` clears it.
  void selectBrew(int? brewId) => _set(state.copyWith(brewId: () => brewId));

  /// A brew was just saved: it is Taste & Fix's now, and it recorded the
  /// dial, so switching methods restores again.
  void brewed(int brewId) {
    _dialed = false;
    selectBrew(brewId);
  }

  /// Brings back the grinder and grind of the newest brew of the picked
  /// bean × method (CLAUDE.md §21), so switching beans or espresso /
  /// filter finds the dial where that brew left it. Nothing brewed yet,
  /// or its grinder is gone: the grinder stays as it is.
  Future<void> _restoreGrind() async {
    final WorkContext(:beanId, :method) = state;
    final brew = await ref
        .read(brewRepositoryProvider)
        .watchLatest(beanId: beanId, method: method)
        .first;
    if (brew == null || !ref.mounted) return;
    // The pick moved on while this was looked up.
    if (state.beanId != beanId || state.method != method) return;
    await useGrindOf(brew);
  }

  /// Picks [brew]'s grinder and turns it to the brew's grind, if that
  /// grinder still exists.
  Future<void> useGrindOf(Brew brew) async {
    final (grinderId, ticks) = (brew.grinderId, brew.grindTicks);
    if (grinderId == null || ticks == null) return;
    final grinders = ref.read(grinderRepositoryProvider);
    if (await grinders.byId(grinderId) == null || !ref.mounted) return;
    selectGrinder(grinderId);
    await grinders.setPosition(grinderId, ticks);
  }

  /// Whether [next] changed anything.
  bool _set(WorkContext next) {
    if (next == state) return false;
    state = next;
    unawaited(
      ref
          .read(settingsRepositoryProvider)
          .write(_key, jsonEncode(next.toJson())),
    );
    return true;
  }
}
