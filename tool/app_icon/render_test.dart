// Renders the launcher icon sources from the dial-cup logo (ADR 0014). Run `flutter test tool/app_icon/render_test.dart`, then
// `dart run flutter_launcher_icons`.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/dial_cup_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _size = 1024.0;

Future<void> _render(
  WidgetTester tester,
  String file, {
  required double scale,
  required DialCupLogoStyle style,
  Color? background,
  Color? ink,
}) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      theme: DialInTheme.light(),
      home: Center(
        child: RepaintBoundary(
          key: key,
          child: Container(
            width: _size,
            height: _size,
            color: background ?? Colors.transparent,
            alignment: Alignment.center,
            child: ink == null
                ? DialCupLogo(size: _size * scale, style: style)
                : ColorFiltered(
                    colorFilter: ColorFilter.mode(ink, BlendMode.srcIn),
                    child: DialCupLogo(size: _size * scale, style: style),
                  ),
          ),
        ),
      ),
    ),
  );
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('tool/app_icon/$file').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('app icon sources', (tester) async {
    tester.view
      ..physicalSize = const Size(_size, _size)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // iOS, web and legacy Android: the tile's face edge to edge, the
    // platform rounds it.
    await _render(
      tester,
      'icon.png',
      scale: 1,
      style: DialCupLogoStyle.bleed,
    );
    // Android adaptive: the launcher insets this by 16 % and masks it.
    await _render(
      tester,
      'foreground.png',
      scale: 0.72,
      style: DialCupLogoStyle.art,
    );
    // Android 13 themed icons: the silhouette only.
    await _render(
      tester,
      'monochrome.png',
      scale: 0.72,
      style: DialCupLogoStyle.art,
      ink: Colors.white,
    );
  });
}
