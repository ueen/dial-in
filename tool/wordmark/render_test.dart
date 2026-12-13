// Renders the "Dialyn Brew" wordmark for the README. Run
// `flutter test tool/wordmark/render_test.dart`; it writes
// docs/media/wordmark.png (clear) and wordmark-dark.png (on a cream card).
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

const _size = Size(640, 450);

/// Room between the wordmark and its card's edge (dark variant).
const _cardPad = 28.0;
const _scale = 2.0;
const Color _ink = DialInColors.ink;

/// Dotless i and dotless j: the i takes the grinder dial for a dot, the j
/// a coffee drop, and a yellow u behind the j turns it into a y.
const _word = 'Dıalȷn';
const _origin = Offset(14, 132);
const _fontSize = 200.0;

/// Each letter hops and leans a little, like hand-set type.
const _tilt = [-5.0, 4.0, -3.0, 5.0, -4.0, 3.0];
const _hop = [0.0, -8.0, 3.0, -7.0, 4.0, -3.0];

/// Extra room before the j, for the u behind it.
const _shift = [0.0, 0.0, 0.0, 0.0, 70.0, 80.0];

/// The grinder dial that dots the first i.
const _dialSize = 84.0;

/// The filter dripper over the j, dripping its dot.
const _dripperSize = 100.0;

/// The part of the dripper icon down to its foot (its own small drop is
/// cut off: the j's coffee drop takes its place).
const _dripperCut = 0.79;

/// How far the j's stem middle sits in from its box's right edge.
const _stemInset = 21.0;

/// How far the u's right stem middle sits in from its right edge.
const _uStemInset = 19.0;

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
          .shift(_origin + Offset(_shift[i], 0)),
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

/// The j's stem, where its dot sits.
double _stemX(Rect j) => j.right - _stemInset;

/// The coffee drop's round radius and its point's height over the middle.
const _dropR = 17.0;
const _dropH = 31.0;

/// The middle of the j's coffee drop, in the j's frame.
Offset _dropCenter(Rect j) => Offset(_stemX(j), _xHeight() - 53);

/// Where the dripper's foot sits: just over the drop, in the j's lean.
Offset _dripperFoot() {
  final j = _boxes()[4];
  return _turn(
    _dropCenter(j) + Offset(0, -_dropH - 5 + _hop[4]),
    j.center + Offset(0, _hop[4]),
    _tilt[4],
  );
}

/// "Dialyn" over "Brew", the letters hopping a little. The first i is
/// dotted with the grinder dial (drawn on top as a widget); the y is an
/// ink j, dotted with a coffee drop from a filter dripper, over a yellow
/// u, so the ink reads as an i and the whole as a y. "Brew" leans on the
/// yellow marker stroke of Brew's method tabs.
class WordmarkPainter extends CustomPainter {
  const WordmarkPainter();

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
    // Shades first, so none falls over a neighbour.
    for (final (i, box) in boxes.indexed) {
      _inLetter(canvas, i, box, () {
        _text(
          _word[i],
          _fontSize,
          DialInColors.latte,
        ).paint(canvas, box.topLeft + const Offset(7, 7));
        if (i == 4) _u(canvas, box, DialInColors.latte, const Offset(7, 7));
      });
    }
    for (final (i, box) in boxes.indexed) {
      _inLetter(canvas, i, box, () {
        if (i == 4) _u(canvas, box, DialInColors.yellow, Offset.zero);
        _text(_word[i], _fontSize, _ink).paint(canvas, box.topLeft);
        if (i == 4) _dot(canvas, box);
      });
    }
    _brew(canvas, boxes.last.right, _baseline());
  }

  /// A yellow u behind the j, its right stem under the j's: with the j's
  /// tail it makes the y.
  void _u(Canvas canvas, Rect j, Color color, Offset shift) {
    final u = _text('u', _fontSize, color);
    u.paint(
      canvas,
      Offset(_stemX(j) - u.width + _uStemInset, j.top) + shift,
    );
  }

  /// A drop of coffee for the j's dot, so "jn" reads as "in".
  void _dot(Canvas canvas, Rect j) {
    final c = _dropCenter(j);
    final drop = inkWobble(
      _drop(c, _dropR, _dropH),
      amplitude: 0.5,
      seed: 5,
    );
    canvas
      ..drawPath(drop.shift(const Offset(4, 4)), Paint()..color = _ink)
      ..drawPath(drop, Paint()..color = DialInColors.roast)
      ..drawPath(drop, _stroke(4.5));
    final swash = Path()
      ..moveTo(c.dx - 9, c.dy + 3)
      ..quadraticBezierTo(c.dx - 10, c.dy - 6, c.dx - 4, c.dy - 11);
    canvas.drawPath(
      swash,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
  }

  /// A drop of coffee: round below [c] with radius [r], its shoulders
  /// curving up into a soft point [h] above [c].
  Path _drop(Offset c, double r, double h) {
    final tip = c - Offset(0, h);
    return Path()
      ..moveTo(tip.dx, tip.dy)
      ..cubicTo(
        tip.dx + r * 0.55,
        tip.dy + h * 0.25,
        c.dx + r,
        c.dy - r * 0.55,
        c.dx + r,
        c.dy,
      )
      ..arcToPoint(Offset(c.dx - r, c.dy), radius: Radius.circular(r))
      ..cubicTo(
        c.dx - r,
        c.dy - r * 0.55,
        tip.dx - r * 0.55,
        tip.dy + h * 0.25,
        tip.dx,
        tip.dy,
      )
      ..close();
  }

  /// "Brew", leaning back, on a yellow marker stroke under "lyn".
  void _brew(Canvas canvas, double right, double baseline) {
    // Ink on the yellow, in both themes.
    final brew = _text('Brew', 104, _ink);
    final at = Offset(right - brew.width - 4, baseline + 34);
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

  @override
  bool shouldRepaint(WordmarkPainter old) => false;
}

/// A cream card, so the wordmark reads on a dark page.
class _CardPainter extends CustomPainter {
  const _CardPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final card = inkWobble(
      Path()..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(8).translate(-2, -2),
          const Radius.circular(40),
        ),
      ),
      amplitude: 0.6,
      seed: 2,
    );
    canvas
      ..drawPath(card.shift(const Offset(6, 6)), Paint()..color = _ink)
      ..drawPath(card, Paint()..color = DialInColors.cream)
      ..drawPath(
        card,
        Paint()
          ..color = _ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
  }

  @override
  bool shouldRepaint(_CardPainter old) => false;
}

Future<void> _render(
  WidgetTester tester,
  String file, {
  required bool card,
}) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      theme: DialInTheme.light(),
      home: Center(
        child: RepaintBoundary(
          key: key,
          child: CustomPaint(
            painter: card ? const _CardPainter() : null,
            child: Padding(
              padding: EdgeInsets.all(card ? _cardPad : 0),
              child: SizedBox.fromSize(
                size: _size,
                child: Stack(
                  children: [
                    const CustomPaint(
                      size: _size,
                      painter: WordmarkPainter(),
                    ),
                    Positioned(
                      left: _dripperFoot().dx - _dripperSize / 2,
                      top: _dripperFoot().dy - _dripperSize * _dripperCut,
                      child: Transform.rotate(
                        angle: _rad(_tilt[4]),
                        alignment: Alignment.bottomCenter,
                        child: const ClipRect(
                          child: Align(
                            alignment: Alignment.topCenter,
                            heightFactor: _dripperCut,
                            child: ComicIcon(
                              ComicIconKind.dripper,
                              size: _dripperSize,
                              shadow: true,
                            ),
                          ),
                        ),
                      ),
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
      ..physicalSize = (_size + const Offset(_cardPad, _cardPad) * 2) * _scale
      ..devicePixelRatio = _scale;
    addTearDown(tester.view.reset);
    await _render(tester, 'wordmark.png', card: false);
    await _render(tester, 'wordmark-dark.png', card: true);
  });
}
