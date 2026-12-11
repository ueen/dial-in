// Renders the README screenshots (docs/media/screen-*.png) from the real
// app on an in-memory database, with real fonts. Run
// `flutter test --dart-define=FLAVOR=prod tool/screenshots/render_test.dart`.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:alchemist/alchemist.dart' show loadFonts;
import 'package:dial_in/app/router.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/data/local/drift_repositories.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/features/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../test/helpers/pump_dial_in.dart';

const _bean = 'Ethiopia Guji';

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  final view = tester.view;
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  await tester.runAsync(() async {
    // The root layer already scales by the device pixel ratio.
    final image = await layer.toImage(Offset.zero & view.physicalSize);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(
      'docs/media/screen-$name.png',
    ).writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('README screenshots', (tester) async {
    await loadFonts();
    final db = await tester.pumpDialIn(withBean: false, withGrinder: true);
    // Phone size at 2x keeps the files small.
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    await tester.runAsync<void>(
      () => DriftBeanRepository(db).add(
        BeanDraft(
          roastLevel: RoastLevel.mediumLight,
          title: _bean,
          roastDate: DateTime.now().subtract(const Duration(days: 12)),
        ),
      ),
    );
    await settleDrift(tester);

    // Beans → pick → Brew.
    await tester.tap(find.widgetWithText(WorkflowTile, 'Beans'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_bean));
    await tester.pumpAndSettle();
    await _shot(tester, 'brew');

    // Brew → Fix taste → sour and silky.
    await tester.tap(find.widgetWithText(ChunkyButton, 'Fix taste'));
    await settleDrift(tester);
    await tester.tap(find.text('Sharp, tangy'));
    await tester.pumpAndSettle();
    // Up a little, so the fix card and the whole grid show.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
    await _shot(tester, 'taste');

    GoRouter.of(tester.element(find.byType(Navigator).first)).go(Routes.home);
    await settleDrift(tester);
    await _shot(tester, 'home');

    await tester.tap(find.widgetWithText(WorkflowTile, 'Grind'));
    await settleDrift(tester);
    await _shot(tester, 'grind');

    await tester.disposeDialIn(db);
  });
}
