import 'package:dial_in/app/app.dart';
import 'package:dial_in/data/local/app_database.dart';
import 'package:dial_in/data/local/drift_repositories.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/data/services/brew_cues.dart';
import 'package:dial_in/data/services/photo_picker.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/features/beans/photo/bean_photo_flow.dart';
import 'package:dial_in/features/brew/espresso_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// The bean [PumpDialIn.pumpDialIn] adds unless `withBean: false`.
const testBean = 'Ethiopia Guji';

/// The grinder [PumpDialIn.pumpDialIn] adds with `withGrinder: true`, set
/// to `2.1`.
const testGrinder = 'Test grinder';

/// A tiny caramel square, standing in for a photo of a bag.
final Uint8List testPhoto = img.encodeJpg(
  img.Image(width: 8, height: 8)..clear(img.ColorRgb8(214, 165, 106)),
);

/// Hands out [testPhoto] (or `null`, as if cancelled) without a camera.
class FakePhotoPicker implements PhotoPicker {
  final picked = <PhotoSource>[];
  bool cancel = false;

  @override
  bool get canUseCamera => true;

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    picked.add(source);
    return cancel ? null : testPhoto;
  }
}

/// Counts the filter guide's cues instead of chiming and buzzing.
class FakeBrewCues implements BrewCues {
  int steps = 0;
  int dones = 0;
  bool awake = false;

  @override
  void step() => steps++;

  @override
  void done() => dones++;

  @override
  void keepAwake({required bool on}) => awake = on;
}

/// Pumps the whole app on an in-memory database, phone-sized.
extension PumpDialIn on WidgetTester {
  Future<AppDatabase> pumpDialIn({
    Locale locale = const Locale('en'),
    bool withBean = true,
    bool withGrinder = false,
    PhotoPicker? photoPicker,
    BrewCues? brewCues,
    DateTime Function()? clock,
  }) async {
    platformDispatcher.localesTestValue = [locale];
    addTearDown(platformDispatcher.clearLocalesTestValue);
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    if (withBean) {
      await runAsync(
        () => DriftBeanRepository(db).add(
          const BeanDraft(roastLevel: RoastLevel.mediumLight, title: testBean),
        ),
      );
    }
    if (withGrinder) {
      await runAsync(
        () => DriftGrinderRepository(db).save(
          const Grinder(
            id: Grinder.unsaved,
            name: testGrinder,
            scale: GrinderScale(),
            position: 28, // 2.1
          ),
        ),
      );
    }
    await pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          photoPickerProvider.overrideWithValue(
            photoPicker ?? FakePhotoPicker(),
          ),
          // The crop screen decodes in an isolate, which never finishes
          // under fake async: use the picked photo as it is.
          cropPhotoProvider.overrideWithValue((_, image) async => image),
          brewCuesProvider.overrideWithValue(brewCues ?? FakeBrewCues()),
          if (clock != null) clockProvider.overrideWithValue(clock),
        ],
        child: const DialInApp(),
      ),
    );
    await pumpAndSettle();
    return db;
  }

  /// Unmounts the app (cancelling Drift's stream timers) and closes [db].
  Future<void> disposeDialIn(AppDatabase db) async {
    await pumpWidget(const SizedBox());
    // Drift's stream cleanup timer; then close on the real event loop
    // (closing under fake async never completes).
    await pump(const Duration(seconds: 1));
    await runAsync(db.close);
  }
}

/// Lets Drift's transactions finish: they need the real event loop.
Future<void> settleDrift(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}
