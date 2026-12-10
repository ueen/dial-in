import 'package:dial_in/app/app.dart';
import 'package:dial_in/data/local/app_database.dart';
import 'package:dial_in/data/local/drift_repositories.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/data/services/backup_files.dart';
import 'package:dial_in/data/services/brew_cues.dart';
import 'package:dial_in/data/services/live_camera.dart';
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

/// Hands out [testPhoto] from the "gallery" (or `null`, as if cancelled).
class FakePhotoPicker implements PhotoPicker {
  int picks = 0;
  bool cancel = false;

  @override
  Future<Uint8List?> pickFromGallery() async {
    picks++;
    return cancel ? null : testPhoto;
  }
}

/// A grey box for a camera feed; shoots [testPhoto].
class FakeLiveCamera implements LiveCamera {
  FakeLiveCamera({this.available = true});

  final bool available;
  int shots = 0;
  bool isOpen = false;

  @override
  Future<void> open() async {
    if (!available) throw const PhotoUnavailable('no camera');
    isOpen = true;
  }

  @override
  double get aspectRatio => 3 / 4;

  @override
  Widget preview() => const ColoredBox(color: Colors.grey);

  @override
  Future<Uint8List> shoot() async {
    shots++;
    return testPhoto;
  }

  @override
  Future<void> close() async => isOpen = false;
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

/// Keeps exported backups in memory; [pick] hands back [next].
class FakeBackupFiles implements BackupFiles {
  final saved = <String, Uint8List>{};
  Uint8List? next;

  @override
  Future<void> save(String name, Uint8List bytes) async => saved[name] = bytes;

  @override
  Future<Uint8List?> pick() async => next;
}

/// Pumps the whole app on an in-memory database, phone-sized.
extension PumpDialIn on WidgetTester {
  Future<AppDatabase> pumpDialIn({
    Locale locale = const Locale('en'),
    bool withBean = true,
    bool withGrinder = false,
    PhotoPicker? photoPicker,
    LiveCamera? camera,
    BrewCues? brewCues,
    DateTime Function()? clock,
    BackupFiles? backupFiles,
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
          liveCameraProvider.overrideWithValue(
            () => camera ?? FakeLiveCamera(),
          ),
          // The cut runs in an isolate, which never finishes under fake
          // async: keep the photo as it is.
          cutPhotoProvider.overrideWithValue((image, _) async => image),
          brewCuesProvider.overrideWithValue(brewCues ?? FakeBrewCues()),
          backupFilesProvider.overrideWithValue(
            backupFiles ?? FakeBackupFiles(),
          ),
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
