import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/ink_line.dart';
import 'package:flutter/material.dart';

/// How much of the logo to draw.
enum DialCupLogoStyle {
  /// The whole C4 tile: yellow, outlined, with its hard shadow (home).
  tile,

  /// The tile's face edge to edge, no outline or shadow: the launcher
  /// cuts its own shape (iOS, web, legacy Android).
  bleed,

  /// Cup, saucer and heat line on a clear background (Android adaptive
  /// foreground and themed icon).
  art,
}

/// The Dialyn Brew logo: the design canvas's "C4 · Flat, hand-inked" drawing,
/// a cup whose crema is a grinder dial (yellow cap, orange marker) on its
/// saucer, with C2's squiggly heat line (docs/adr/0014). The app icon and
/// the home mark use it; the Brew symbol is its own drawing
/// (`ComicIconKind.cup`).
class DialCupLogo extends StatelessWidget {
  const DialCupLogo({
    this.size = 56,
    this.style = DialCupLogoStyle.tile,
    this.semanticLabel,
    super.key,
  });

  final double size;
  final DialCupLogoStyle style;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    image: semanticLabel != null,
    excludeSemantics: true,
    child: CustomPaint(
      size: Size.square(size),
      painter: DialCupLogoPainter(style: style),
    ),
  );
}

/// Draws the logo on the canvas's 240-unit grid, scaled to fit.
class DialCupLogoPainter extends CustomPainter {
  const DialCupLogoPainter({this.style = DialCupLogoStyle.tile});

  final DialCupLogoStyle style;

  static const _grid = 240.0;
  static const Color _ink = DialInColors.ink;

  /// The tile's face, a squircle with uneven corners as drawn.
  static final _tile = Path()
    ..moveTo(60, 10)
    ..lineTo(178, 10)
    ..cubicTo(214, 10, 228, 26, 228, 62)
    ..lineTo(228, 176)
    ..cubicTo(228, 212, 212, 228, 176, 228)
    ..lineTo(58, 228)
    ..cubicTo(24, 228, 10, 214, 10, 178)
    ..lineTo(10, 60)
    ..cubicTo(10, 26, 24, 10, 60, 10)
    ..close();

  /// The face without outline: x and y 10–228.
  static const _face = Rect.fromLTRB(10, 10, 228, 228);

  static final _body = Path()
    ..moveTo(50, 88)
    ..cubicTo(50, 148, 82, 184, 120, 184)
    ..cubicTo(146, 184, 166, 170, 178, 150)
    ..cubicTo(204, 156, 228, 140, 224, 116)
    ..cubicTo(220, 96, 200, 92, 188, 104)
    ..cubicTo(190, 98, 190, 94, 190, 88)
    ..arcToPoint(
      const Offset(50, 88),
      radius: const Radius.elliptical(70, 46),
      clockwise: false,
    )
    ..close()
    // The handle's hole.
    ..moveTo(188, 116)
    ..cubicTo(198, 108, 210, 110, 211, 121)
    ..cubicTo(212, 134, 198, 142, 184, 140)
    ..cubicTo(187, 132, 188, 124, 188, 116)
    ..close();

  static final _shade = Path()
    ..moveTo(158, 40)
    ..cubicTo(182, 96, 176, 150, 128, 196)
    ..lineTo(250, 196)
    ..lineTo(250, 40)
    ..close();

  /// The coffee fills the cup almost to the brim; the crema is the dial.
  static const _crema = Offset(120, 92);
  static const _cremaR = Size(57, 35);

  /// The grinder's yellow cap at the dial's centre.
  static const _cap = Offset(120, 90);
  static const _capR = Size(21, 13);

  static final _capSide = Path()
    ..moveTo(_cap.dx - _capR.width, _cap.dy)
    ..lineTo(_cap.dx - _capR.width, _cap.dy + 5)
    ..arcToPoint(
      Offset(_cap.dx + _capR.width, _cap.dy + 5),
      radius: Radius.elliptical(_capR.width, _capR.height),
      clockwise: false,
    )
    ..lineTo(_cap.dx + _capR.width, _cap.dy)
    ..close();

  static final _marker = Path()
    ..moveTo(120, 140)
    ..lineTo(109, 157)
    ..lineTo(131, 157)
    ..close();

  /// C2's heat line, a wave that rises into a small curl, standing where
  /// C4 has its short one: foot at (92, 38), over the rim's left half.
  static final _curl = Path()
    ..moveTo(92, 38)
    ..cubicTo(85, 28.2, 99, 24, 92, 14.2)
    ..cubicTo(89.2, 10, 93.4, 5.8, 97.6, 7.2)
    ..cubicTo(101.1, 8.6, 100.4, 13.5, 96.9, 13.5);

  /// The light hand wobble; fill and line move together.
  static Path _wobble(Path p, int seed) =>
      inkWobble(p, amplitude: 0.5, seed: seed);

  static Rect _oval(double cx, double cy, double rx, double ry) =>
      Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2);

  static Path _ovalPath(double cx, double cy, double rx, double ry) =>
      Path()..addOval(_oval(cx, cy, rx, ry));

  static Paint _fill(Color color) => Paint()..color = color;

  static Paint _stroke(double width, [Color color = _ink]) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  static final _tileFill = Paint()
    ..shader = ui.Gradient.linear(
      const Offset(0, 10),
      const Offset(0, 228),
      const [Color(0xFFFFDC78), Color(0xFFF6C24C)],
    );

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    if (side <= 0) return;
    // The tile shows the whole grid; bleed and art show only its face.
    final view = style == DialCupLogoStyle.tile
        ? const Rect.fromLTWH(0, 0, _grid, _grid)
        : _face;
    final k = side / view.width;
    // Lines never thinner than 1.6 px on screen (a small home mark).
    double width(double units) => math.max(units, 1.6 / k);
    canvas
      ..save()
      ..translate((size.width - side) / 2, (size.height - side) / 2)
      ..scale(k)
      ..translate(-view.left, -view.top);
    switch (style) {
      case DialCupLogoStyle.tile:
        canvas
          ..drawPath(_tile.shift(const Offset(7, 7)), _fill(_ink))
          ..drawPath(_tile, _tileFill)
          ..save()
          ..clipPath(_tile);
      case DialCupLogoStyle.bleed:
        canvas.drawRect(_face, _tileFill);
      case DialCupLogoStyle.art:
        break;
    }
    canvas
      ..save()
      ..translate(120, 122)
      ..scale(0.9)
      ..translate(-120, -120);
    _saucer(canvas, width);
    _cup(canvas, width);
    // The heat line, a touch bigger than drawn so it reads small too.
    canvas
      ..save()
      ..translate(92, 38)
      ..scale(1.1)
      ..translate(-92, -38)
      ..drawPath(
        _wobble(_curl, 23),
        _stroke(width(4.4) / 1.1, _ink.withValues(alpha: 0.85)),
      )
      ..restore()
      ..restore();
    if (style != DialCupLogoStyle.art) {
      // The white swash, top left, instead of gloss.
      canvas.drawPath(
        Path()
          ..moveTo(34, 58)
          ..cubicTo(40, 36, 54, 24, 84, 20),
        _stroke(6, const Color(0xFFFFF6D6).withValues(alpha: 0.9)),
      );
    }
    if (style == DialCupLogoStyle.tile) {
      canvas
        ..restore()
        ..drawPath(_wobble(_tile, 9), _stroke(width(5)));
    }
    canvas.restore();
  }

  void _saucer(Canvas canvas, double Function(double) width) {
    final foot = _wobble(_ovalPath(120, 183, 100, 42), 1);
    final plate = _wobble(_ovalPath(120, 176, 100, 42), 2);
    canvas
      ..save()
      ..translate(120, 176)
      ..rotate(4 * math.pi / 180)
      ..translate(-120, -176)
      ..drawPath(foot, _fill(DialInColors.cupShade))
      ..drawPath(foot, _stroke(width(4)))
      ..drawPath(plate, _fill(DialInColors.cup))
      ..drawPath(plate, _stroke(width(4)))
      ..drawOval(_oval(120, 178, 58, 20), _fill(DialInColors.dialFace))
      ..drawPath(
        Path()
          ..moveTo(34, 170)
          ..cubicTo(42, 152, 70, 142, 104, 138),
        _stroke(5, Colors.white),
      )
      ..restore();
  }

  void _cup(Canvas canvas, double Function(double) width) {
    canvas
      ..save()
      ..translate(120, 120)
      ..rotate(-6 * math.pi / 180)
      ..translate(-120, -120);
    final body = _wobble(_body, 4)..fillType = PathFillType.evenOdd;
    final rim = _wobble(_ovalPath(120, 88, 70, 46), 5);
    final crema = _wobble(
      _ovalPath(_crema.dx, _crema.dy, _cremaR.width, _cremaR.height),
      6,
    );
    final cap = _oval(_cap.dx, _cap.dy, _capR.width, _capR.height);
    canvas
      ..drawOval(
        _oval(128, 184, 60, 12),
        _fill(DialInColors.espresso.withValues(alpha: 0.22)),
      )
      ..drawPath(body, _fill(DialInColors.cup))
      ..save()
      ..clipPath(body)
      ..drawPath(_shade, _fill(DialInColors.cupShade))
      ..restore()
      ..drawPath(
        Path()
          ..moveTo(62, 104)
          ..cubicTo(64, 136, 76, 160, 96, 172),
        _stroke(6, Colors.white.withValues(alpha: 0.9)),
      )
      ..drawPath(body, _stroke(width(4)))
      ..drawPath(rim, _fill(DialInColors.dialFace))
      ..drawPath(rim, _stroke(width(4)))
      // Espresso up to the rim's inner edge.
      ..drawOval(_oval(120, 90, 64, 40), _fill(DialInColors.espresso))
      ..drawPath(
        crema,
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(108, 82),
            72,
            const [Color(0xFFEFC68C), DialInColors.latte, Color(0xFFC58D55)],
            const [0, 0.6, 1],
          ),
      )
      ..drawPath(crema, _stroke(width(3)));
    // 20 ticks round the crema, long at the cardinal points.
    final ticks = _stroke(width(2.6), DialInColors.cream);
    for (var i = 0; i < 20; i++) {
      final a = 2 * math.pi * i / 20;
      final d = Offset(math.cos(a), math.sin(a));
      final long = i % 5 == 0;
      final from = long ? 0.6 : 0.74;
      canvas.drawLine(
        _crema + Offset(d.dx * _cremaR.width, d.dy * _cremaR.height) * from,
        _crema + Offset(d.dx * _cremaR.width, d.dy * _cremaR.height) * 0.92,
        ticks,
      );
    }
    canvas
      ..drawOval(
        _oval(128, 101, 22, 12),
        _fill(DialInColors.espresso.withValues(alpha: 0.45)),
      )
      ..drawPath(_capSide, _fill(const Color(0xFFDBA23A)))
      ..drawPath(_capSide, _stroke(width(3)))
      ..drawOval(cap, _fill(DialInColors.yellow))
      ..drawOval(cap, _stroke(width(3)))
      ..drawPath(
        Path()
          ..moveTo(106, 85)
          ..cubicTo(110, 81, 119, 80, 126, 81),
        _stroke(3, Colors.white),
      )
      ..drawPath(_marker, _fill(DialInColors.orange))
      ..drawPath(_marker, _stroke(width(3)))
      ..restore();
  }

  @override
  bool shouldRepaint(DialCupLogoPainter old) => old.style != style;
}
