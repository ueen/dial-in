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
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/core/widgets/ink_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _size = Size(620, 320);
const _scale = 2.0;
const Color _ink = DialInColors.ink;
const _word = 'Dıalyn';
const _origin = Offset(14, 62);
const _fontSize = 200.0;

/// Each letter hops and leans a little, like hand-set type.
const _tilt = [-5.0, 4.0, -3.0, 5.0, -4.0, 3.0];
const _hop = [0.0, -8.0, 3.0, -7.0, 4.0, -3.0];

/// The grinder dial that dots the first i.
const _dialSize = 84.0;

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

/// Where each letter of [_word] sits, before its hop and lean.
List<Rect> _boxes() {
  final word = _text(_word, _fontSize, _ink);
  return [
    for (var i = 0; i < _word.length; i++)
      word
          .getBoxesForSelection(
            TextSelection(baseOffset: i, extentOffset: i + 1),
          )
          .first
          .toRect()
          .shift(_origin),
  ];
}

double _baseline() =>
    _origin.dy +
    _text(_word, _fontSize, _ink).computeLineMetrics().first.ascent;

double _xHeight() => _baseline() - _fontSize * 0.525;

double _rad(double deg) => deg * math.pi / 180;

/// [p] turned by [deg] around [c].
Offset _turn(Offset p, Offset c, double deg) {
  final a = _rad(deg);
  final d = p - c;
  return c +
      Offset(
        d.dx * math.cos(a) - d.dy * math.sin(a),
        d.dx * math.sin(a) + d.dy * math.cos(a),
      );
}

/// The middle of the first i's dot, which the grinder dial takes.
Offset _dialCenter() {
  final b = _boxes()[1];
  final c = b.center + Offset(0, _hop[1]);
  return _turn(
    Offset(b.center.dx, _xHeight() - 40) + Offset(0, _hop[1]),
    c,
    _tilt[1],
  );
}

/// "Dialyn" over "Brew", the letters hopping a little. The first i is
/// dotted with the grinder dial (drawn on top as a widget); the y wears a
/// coffee splash for a dot, so "yn" reads as "in", and its bowl holds the
/// dial's orange marker as a wedge. "Brew" leans on the yellow marker
/// stroke of Brew's method tabs.
class WordmarkPainter extends CustomPainter {
  const WordmarkPainter({required this.letters});

  final Color letters;

  Paint _stroke(double w) => Paint()
    ..color = _ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeJoin = StrokeJoin.round;

  /// Runs [draw] in letter [i]'s frame: hopped and leaned about its middle.
  void _inLetter(Canvas canvas, int i, Rect box, void Function() draw) {
    final c = box.center + Offset(0, _hop[i]);
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(_rad(_tilt[i]))
      ..translate(-box.center.dx, -box.center.dy);
    draw();
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final boxes = _boxes();
    final xHeight = _xHeight();
    // Shades first, so none falls over a neighbour.
    for (final (i, box) in boxes.indexed) {
      _inLetter(canvas, i, box, () {
        _text(
          _word[i],
          _fontSize,
          DialInColors.latte,
        ).paint(canvas, box.topLeft + const Offset(7, 7));
      });
    }
    for (final (i, box) in boxes.indexed) {
      _inLetter(canvas, i, box, () {
        _text(_word[i], _fontSize, letters).paint(canvas, box.topLeft);
        if (_word[i] == 'y') _dressY(canvas, box, xHeight);
      });
    }
    _brew(canvas, boxes.first.left, _baseline());
  }

  /// The y: a wedge in its bowl, a coffee splash for a dot.
  void _dressY(Canvas canvas, Rect y, double xHeight) {
    final cx = y.center.dx + 2;
    final wedge = inkWobble(
      Path()
        ..moveTo(cx - 22, xHeight - 14)
        ..lineTo(cx + 22, xHeight - 14)
        ..lineTo(cx, xHeight + 40)
        ..close(),
      amplitude: 0.6,
      seed: 3,
    );
    canvas
      ..drawPath(wedge, Paint()..color = DialInColors.orange)
      ..drawPath(wedge, _stroke(5));
    _splash(canvas, Offset(cx + 4, xHeight - 52), 21);
  }

  /// "Brew", leaning back, on a yellow marker stroke tucked under "Dia"
  /// (left of the y's tail).
  void _brew(Canvas canvas, double left, double baseline) {
    // Ink on the yellow, in both themes.
    final brew = _text('Brew', 96, _ink);
    final at = Offset(left + 44, baseline + 6);
    final c = at + Offset(brew.width / 2, brew.height / 2);
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(_rad(-4))
      ..translate(-c.dx, -c.dy);
    final mark = inkWobble(
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            at.dx - 16,
            at.dy + brew.height * 0.5,
            brew.width + 28,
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
    canvas.restore();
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
          child: SizedBox.fromSize(
            size: _size,
            child: Stack(
              children: [
                CustomPaint(
                  size: _size,
                  painter: WordmarkPainter(letters: letters),
                ),
                Positioned(
                  left: _dialCenter().dx - _dialSize / 2,
                  top: _dialCenter().dy - _dialSize / 2,
                  child: Transform.rotate(
                    angle: _rad(-12),
                    child: const ComicIcon(
                      ComicIconKind.dial,
                      size: _dialSize,
                      shadow: true,
                    ),
                  ),
                ),
              ],
            ),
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
