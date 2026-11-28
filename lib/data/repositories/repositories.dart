import 'dart:typed_data';

import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grinder.dart';

// Repository interfaces. Features only depend on these; v1 implements them
// with Drift (lib/data/local), a sync layer can be added next to it later.

abstract interface class BeanRepository {
  /// All beans, newest first.
  Stream<List<Bean>> watchAll();

  Future<Bean?> byId(int id);

  Future<Bean> add(BeanDraft bean);

  Future<Bean> update(int id, BeanDraft bean);

  /// Deletes the bean with its photo and saved grind settings.
  Future<void> delete(int id);

  /// The bean's square label photo (JPEG), `null` without one.
  Stream<Uint8List?> watchPhoto(int beanId);

  /// Sets the photo, or removes it with `null`.
  Future<void> setPhoto(int beanId, Uint8List? jpeg);
}

abstract interface class GrinderRepository {
  /// All grinders in the order they were added.
  Stream<List<Grinder>> watchAll();

  Future<Grinder?> byId(int id);

  /// Inserts an unsaved grinder ([Grinder.unsaved] id) or updates an
  /// existing one. Returns the saved grinder.
  Future<Grinder> save(Grinder grinder);

  /// Stores where the physical dial was left. Cheap, called often.
  Future<void> setPosition(int grinderId, int clicks);

  Future<void> delete(int grinderId);
}

abstract interface class GrindSettingRepository {
  /// Saved settings for this bean × grinder × method, newest first.
  Stream<List<GrindSetting>> watchHistory({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    int limit = 20,
  });

  /// Saved settings on this grinder × method for every bean, newest first.
  /// Suggestions are learned from these.
  Stream<List<GrindSetting>> watchForGrinder({
    required int grinderId,
    required BrewMethod method,
    int limit = 200,
  });

  Future<GrindSetting> add({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
    required int clicks,
  });
}

/// Small key → value store for app state (current context, preferences).
abstract interface class SettingsRepository {
  Future<String?> read(String key);

  Future<void> write(String key, String? value);
}
