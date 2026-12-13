// Renders the "Dialyn Brew" wordmark for the README. Run
// `flutter test tool/wordmark/render_test.dart`; it writes
// docs/media/wordmark.png (ink letters) and wordmark-dark.png (cream).
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:alchemist/alchemist.dart' show loadFonts;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/ink_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _size = Size(640, 360);
const _scale = 2.0;

/// "Dialyn" over "Brew": the y's crook holds the grinder's orange marker as
/// a wedge, the i's dot is a coffee splash, and "Brew" sits on the yellow
/// marker stroke of Brew's method tabs.
class WordmarkPainter extends CustomPainter {
  const WordmarkPainter({required this.letters});

  final Color letters;

  static const Color _ink = DialInColors.ink;

  Paint _stroke(double w) => Paint()
    ..color = _ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeJoin = StrokeJoin.round;

  TextPainter _text(String s, double size, Color color) => TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(
        fontFamily: 'BricolageGrotesque',
        fontWeight: FontWeight.w800,
        fontSize: size,
        height: 1,
        letterSpacing: -size * 0.035,
        color: color,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  Rect _box(TextPainter p, int i) => p
      .getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + 1))
      .first
      .toRect();

  @override
  void paint(Canvas canvas, Size size) {
    const origin = Offset(14, 44);
    // A hard drop shade, like the cards' shadow, then the letters.
    _text(
      'Dıalyn',
      200,
      DialInColors.latte,
    ).paint(canvas, origin + const Offset(7, 7));
    final word = _text('Dıalyn', 200, letters)..paint(canvas, origin);

    final metrics = word.computeLineMetrics().first;
    final baseline = origin.dy + metrics.ascent;
    final xHeight = baseline - 200 * 0.525;

    // The y: an orange wedge fills the crook between its arms.
    final y = _box(word, 4).shift(origin);
    // Bricolage's y is a u with a tail: the wedge sits in its bowl, poking
    // above the x-height like the marker under the dial.
    final cx = y.left + y.width * 0.5 + 2;
    final wedge = inkWobble(
      Path()
        ..moveTo(cx - 24, xHeight - 16)
        ..lineTo(cx + 24, xHeight - 16)
        ..lineTo(cx, xHeight + 44)
        ..close(),
      amplitude: 0.6,
      seed: 3,
    );
    canvas
      ..drawPath(wedge, Paint()..color = DialInColors.orange)
      ..drawPath(wedge, _stroke(5));

    // The i: a coffee splash for its dot.
    final i = _box(word, 1).shift(origin);
    _splash(canvas, Offset(i.center.dx + 3, xHeight - 34), 21);

    // "Brew" on a yellow marker stroke, under "lyn".
    // Ink on the yellow, in both themes.
    final brew = _text('Brew', 104, _ink);
    final at = Offset(
      origin.dx + word.width - brew.width - 6,
      baseline + 30,
    );
    final mark = inkWobble(
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            at.dx - 14,
            at.dy + brew.height * 0.5,
            brew.width + 24,
            brew.height * 0.42,
          ),
          const Radius.circular(18),
        ),
      ),
      amplitude: 1.4,
      seed: 8,
    );
    canvas.drawPath(mark, Paint()..color = DialInColors.yellow);
    brew.paint(canvas, at);
  }

  /// A splat: a soft, lumpy blob, a few droplets flung off it, one white
  /// swash.
  void _splash(Canvas canvas, Offset c, double r) {
    const radii = [
      1.3,
      0.78,
      1.08,
      0.74,
      1.22,
      0.8,
      1.38,
      0.76,
      1.02,
      0.72,
      1.16,
      0.8,
    ];
    final pts = [
      for (final (k, f) in radii.indexed)
        c +
            Offset(
                  math.cos(k / radii.length * math.pi * 2 - 0.4),
                  math.sin(k / radii.length * math.pi * 2 - 0.4),
                ) *
                r *
                f,
    ];
    // Smooth through the midpoints, so the lumps stay round.
    Offset mid(int k) => (pts[k % pts.length] + pts[(k + 1) % pts.length]) / 2;
    final blob = Path()..moveTo(mid(0).dx, mid(0).dy);
    for (var k = 1; k <= pts.length; k++) {
      final p = pts[k % pts.length];
      blob.quadraticBezierTo(p.dx, p.dy, mid(k).dx, mid(k).dy);
    }
    blob.close();
    final drops = [
      for (final (a, d, s) in [
        (-0.75, 1.62, 0.24),
        (-2.45, 1.55, 0.17),
        (0.5, 1.6, 0.13),
      ])
        Path()..addOval(
          Rect.fromCircle(
            center: c + Offset(math.cos(a), math.sin(a)) * r * d,
            radius: r * s,
          ),
        ),
    ];
    for (final p in [blob, ...drops]) {
      final w = inkWobble(p, amplitude: 0.5, seed: 11);
      canvas
        ..drawPath(w.shift(const Offset(4, 4)), Paint()..color = _ink)
        ..drawPath(w, Paint()..color = DialInColors.roast)
        ..drawPath(w, _stroke(4.5));
    }
    final swash = Path()
      ..moveTo(c.dx - r * 0.55, c.dy + r * 0.05)
      ..quadraticBezierTo(
        c.dx - r * 0.5,
        c.dy - r * 0.5,
        c.dx - r * 0.05,
        c.dy - r * 0.58,
      );
    canvas.drawPath(
      swash,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(WordmarkPainter old) => old.letters != letters;
}

Future<void> _render(WidgetTester tester, String file, Color letters) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      theme: DialInTheme.light(),
      home: Center(
        child: RepaintBoundary(
          key: key,
          child: CustomPaint(
            size: _size,
            painter: WordmarkPainter(letters: letters),
          ),
        ),
      ),
    ),
  );
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: _scale);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('docs/media/$file').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('wordmark', (tester) async {
    await loadFonts();
    tester.view
      ..physicalSize = _size * _scale
      ..devicePixelRatio = _scale;
    addTearDown(tester.view.reset);
    await _render(tester, 'wordmark.png', DialInColors.ink);
    await _render(tester, 'wordmark-dark.png', DialInColors.cream);
  });
}
