import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:dial_in/core/widgets/ink_line.dart';
import 'package:flutter/material.dart';

/// The four symbols of the C4 hand-inked style (docs/adr/0014): flat fills
/// with one hard shade, a wobbly ink outline and a white swash; with
/// [ComicIcon.shadow] (the home tiles) each part also casts a slightly
/// soft ink shadow. Each is drawn on a 240 × 240 grid (the design canvas's
/// units) and scaled to fit.
enum ComicIconKind { bean, dial, cup, dripper, tasteGrid }

class ComicIcon extends StatelessWidget {
  const ComicIcon(
    this.kind, {
    this.size = 56,
    this.color,
    this.shadow = false,
    this.semanticLabel,
    super.key,
  });

  final ComicIconKind kind;
  final double size;

  /// Slightly soft ink drop shadows under the parts, as on the home tiles.
  final bool shadow;

  /// Main fill colour; each icon has a sensible default.
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ink = DialInTokens.of(context).ink;
    final painter = switch (kind) {
      ComicIconKind.bean => BeanPainter(
        color: color ?? DialInColors.roast,
        ink: ink,
        shadow: shadow,
      ),
      ComicIconKind.dial => _DialIconPainter(
        color: color ?? DialInColors.yellow,
        ink: ink,
        shadow: shadow,
      ),
      ComicIconKind.cup => _CupPainter(
        color: color ?? DialInColors.cup,
        ink: ink,
        shadow: shadow,
      ),
      ComicIconKind.dripper => _DripperPainter(
        color: color ?? DialInColors.filter,
        ink: ink,
        shadow: shadow,
      ),
      ComicIconKind.tasteGrid => _TasteGridPainter(ink: ink, shadow: shadow),
    };
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      child: CustomPaint(size: Size.square(size), painter: painter),
    );
  }
}

/// Shared drawing for the symbols, in 240-unit space.
abstract class _C4Painter extends CustomPainter {
  const _C4Painter({required this.ink, this.shadow = false});

  final Color ink;

  /// Soft ink shadows under the parts (home tiles).
  final bool shadow;

  static const _grid = 240.0;

  /// How far a part's shadow falls, in grid units.
  static const drop = Offset(7, 7);

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    if (side <= 0) return;
    final k = side / _grid;
    // Outline: about 4 % of the icon, never thinner than 2 px or bolder
    // than the cards' line.
    final line = (side * 0.04).clamp(2.0, 4.5) / k;
    canvas
      ..save()
      ..translate((size.width - side) / 2, (size.height - side) / 2)
      ..scale(k);
    if (shadow) drawShadow(canvas, line);
    draw(canvas, line);
    canvas.restore();
  }

  void draw(Canvas canvas, double line);

  /// The parts' silhouettes in ink, shifted by [drop]; under everything.
  void drawShadow(Canvas canvas, double line) {}

  /// [shape] with a hand-inked wobble, about a pixel at 56 px.
  Path wobble(Path shape, int seed) =>
      inkWobble(shape, amplitude: 0.6, seed: seed);

  Paint fill(Color color) => Paint()..color = color;

  /// A drop shadow's paint: ink, slightly soft at the edge.
  Paint get shade => fill(ink)..maskFilter = _soft;
  static const _soft = MaskFilter.blur(BlurStyle.normal, 2.5);

  Paint stroke(double width, [Color? color]) => Paint()
    ..color = color ?? ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  /// Fill, then the ink line on top.
  void inked(Canvas canvas, Path shape, Color color, double line) => canvas
    ..drawPath(shape, fill(color))
    ..drawPath(shape, stroke(line));

  Paint swash(double width, {double opacity = 0.8}) =>
      stroke(width, Colors.white.withValues(alpha: opacity));

  @override
  bool shouldRepaint(covariant _C4Painter old) =>
      old.ink != ink || old.shadow != shadow;
}

/// A coffee bean with its crease and one hard shade. Also used on the roast
/// spectrum and for photo-less beans, so [color] is the roast colour.
class BeanPainter extends _C4Painter {
  const BeanPainter({
    required this.color,
    required super.ink,
    super.shadow,
  });

  final Color color;

  // The design canvas's bean, on a 70-unit grid.
  static final _bean = Path()
    ..moveTo(36, 6)
    ..cubicTo(52, 6, 62, 22, 58, 40)
    ..cubicTo(54, 58, 40, 68, 28, 64)
    ..cubicTo(14, 60, 8, 44, 12, 28)
    ..cubicTo(16, 14, 24, 6, 36, 6)
    ..close();

  static final _shade = Path()
    ..moveTo(44, 0)
    ..cubicTo(66, 20, 62, 54, 30, 72)
    ..lineTo(80, 72)
    ..lineTo(80, 0)
    ..close();

  static final _crease = Path()
    ..moveTo(39, 12)
    ..cubicTo(28, 26, 44, 42, 31, 60);

  static final _glint = Path()
    ..moveTo(20, 24)
    ..cubicTo(22, 16, 28, 11, 34, 10);

  static final Float64List _place =
      (Matrix4.identity()
            ..translateByDouble(116, 116, 0, 1)
            ..rotateZ(-26 * math.pi / 180)
            ..scaleByDouble(2.8, 2.8, 1, 1)
            ..translateByDouble(-35, -35, 0, 1))
          .storage;

  @override
  void drawShadow(Canvas canvas, double line) => canvas.drawPath(
    wobble(_bean.transform(_place), 3).shift(_C4Painter.drop),
    shade,
  );

  @override
  void draw(Canvas canvas, double line) {
    final body = wobble(_bean.transform(_place), 3);
    canvas
      ..drawPath(body, fill(color))
      ..save()
      ..clipPath(body)
      ..drawPath(
        _shade.transform(_place),
        fill(Color.lerp(color, DialInColors.ink, 0.32)!),
      )
      ..restore()
      ..drawPath(_glint.transform(_place), swash(line * 0.9, opacity: 0.6))
      ..drawPath(body, stroke(line))
      ..drawPath(_crease.transform(_place), stroke(line * 0.85));
  }

  @override
  bool shouldRepaint(BeanPainter old) =>
      old.color != color || old.ink != ink || old.shadow != shadow;
}

/// The grinder dial from above: cream face with ticks, a [color] cap and the
/// orange marker at the front.
class _DialIconPainter extends _C4Painter {
  const _DialIconPainter({
    required this.color,
    required super.ink,
    super.shadow,
  });

  final Color color;

  static const _c = Offset(120, 104);
  static const _r = 86.0;
  static const _capR = 36.0;

  @override
  void drawShadow(Canvas canvas, double line) => canvas.drawPath(
    wobble(
      Path()..addOval(Rect.fromCircle(center: _c, radius: _r)),
      5,
    ).shift(_C4Painter.drop),
    shade,
  );

  @override
  void draw(Canvas canvas, double line) {
    final face = wobble(
      Path()..addOval(Rect.fromCircle(center: _c, radius: _r)),
      5,
    );
    inked(canvas, face, DialInColors.dialFace, line);
    final ticks = stroke(line * 0.8);
    for (var i = 0; i < 24; i++) {
      final a = 2 * math.pi * i / 24;
      final d = Offset(math.cos(a), math.sin(a));
      final from = i.isEven && i % 4 == 0 ? 0.68 : 0.78;
      canvas.drawLine(_c + d * _r * from, _c + d * _r * 0.9, ticks);
    }
    canvas.drawArc(
      Rect.fromCircle(center: _c, radius: _capR + 11),
      math.pi * 1.14,
      math.pi * 0.22,
      false,
      swash(line * 0.9),
    );
    final cap = wobble(
      Path()..addOval(Rect.fromCircle(center: _c, radius: _capR)),
      7,
    );
    // The cap stands on the face: its own, shorter shadow.
    if (shadow) canvas.drawPath(cap.shift(const Offset(5, 5)), shade);
    inked(canvas, cap, color, line);
    canvas.drawArc(
      Rect.fromCircle(center: _c, radius: _capR - 11),
      math.pi * 1.12,
      math.pi * 0.28,
      false,
      swash(line * 0.8, opacity: 0.85),
    );
    final marker = Path()
      ..moveTo(_c.dx, _c.dy + _r - 16)
      ..lineTo(_c.dx - 16, _c.dy + _r + 18)
      ..lineTo(_c.dx + 16, _c.dy + _r + 18)
      ..close();
    canvas
      ..drawPath(marker, fill(DialInColors.orange))
      ..drawPath(marker, stroke(line));
  }

  @override
  bool shouldRepaint(_DialIconPainter old) =>
      old.color != color || old.ink != ink || old.shadow != shadow;
}

/// A round cup of coffee, the design board's cup without saucer and steam
/// (the Brew symbol; the app logo is its own drawing, `DialCupLogo`).
class _CupPainter extends _C4Painter {
  const _CupPainter({
    required this.color,
    required super.ink,
    super.shadow,
  });

  final Color color;

  static final _handle = Path()
    ..moveTo(180, 124)
    ..cubicTo(214, 116, 222, 160, 176, 166);

  static final _body = Path()
    ..moveTo(46, 104)
    ..cubicTo(46, 170, 78, 198, 116, 198)
    ..cubicTo(154, 198, 186, 170, 186, 104)
    ..close();

  static const _rim = Rect.fromLTWH(46, 86, 140, 36);

  /// The cup spans about x 46–214, y 86–198: centre it and let it grow
  /// into the room the saucer and steam left.
  void _place(Canvas canvas) => canvas
    ..translate(120, 122)
    ..scale(1.18)
    ..translate(-130, -142);

  @override
  void drawShadow(Canvas canvas, double line) {
    canvas.save();
    _place(canvas);
    // The drop, in the cup's own (scaled) units.
    const d = Offset(6, 6);
    canvas
      ..drawPath(
        _handle.shift(d),
        stroke(11 + line * 2)..maskFilter = _C4Painter._soft,
      )
      ..drawPath(wobble(_body, 13).shift(d), shade)
      ..drawOval(_rim.shift(d), shade)
      ..restore();
  }

  @override
  void draw(Canvas canvas, double line) {
    canvas.save();
    _place(canvas);
    canvas
      ..drawPath(_handle, stroke(11 + line * 2))
      ..drawPath(_handle, stroke(11, color));
    final body = wobble(_body, 13);
    canvas
      ..drawPath(body, fill(color))
      ..save()
      ..clipPath(body)
      ..drawPath(
        Path()
          ..moveTo(150, 96)
          ..cubicTo(170, 140, 160, 180, 120, 206)
          ..lineTo(200, 206)
          ..lineTo(200, 96)
          ..close(),
        fill(DialInColors.cupShade),
      )
      ..restore()
      ..drawPath(body, stroke(line));
    final rim = wobble(Path()..addOval(_rim), 17);
    inked(canvas, rim, DialInColors.dialFace, line);
    canvas
      ..drawOval(
        // The coffee just inside the rim, almost to the brim.
        Rect.fromCenter(center: const Offset(116, 107), width: 116, height: 22),
        fill(DialInColors.espresso),
      )
      ..drawPath(
        Path()
          ..moveTo(92, 104)
          ..cubicTo(100, 100, 112, 99, 124, 100),
        stroke(line * 0.8, DialInColors.latte),
      )
      ..drawPath(
        Path()
          ..moveTo(62, 128)
          ..cubicTo(66, 152, 78, 170, 96, 180),
        swash(line * 1.2, opacity: 0.9),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_CupPainter old) =>
      old.color != color || old.ink != ink || old.shadow != shadow;
}

/// Filter's symbol: a pour-over cone in the filter colour, the coffee bed
/// in its opening and a drop of coffee underneath.
class _DripperPainter extends _C4Painter {
  const _DripperPainter({
    required this.color,
    required super.ink,
    super.shadow,
  });

  final Color color;

  static final _cone = Path()
    ..moveTo(34, 70)
    ..lineTo(92, 166)
    ..quadraticBezierTo(120, 176, 148, 166)
    ..lineTo(206, 70)
    ..close();

  static final _foot = Path()
    ..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(80, 160, 80, 22),
        const Radius.circular(8),
      ),
    );

  static const _rim = Rect.fromLTWH(30, 50, 180, 40);

  static final _drop = Path()
    ..moveTo(120, 194)
    ..cubicTo(106, 214, 110, 228, 120, 228)
    ..cubicTo(130, 228, 134, 214, 120, 194)
    ..close();

  @override
  void drawShadow(Canvas canvas, double line) => canvas
    ..drawPath(wobble(_cone, 23).shift(_C4Painter.drop), shade)
    ..drawPath(_foot.shift(_C4Painter.drop), shade)
    ..drawOval(_rim.shift(_C4Painter.drop), shade);

  @override
  void draw(Canvas canvas, double line) {
    final dark = Color.lerp(color, ink, 0.22)!;
    inked(canvas, wobble(_foot, 29), dark, line);
    final cone = wobble(_cone, 23);
    canvas
      ..drawPath(cone, fill(color))
      ..save()
      ..clipPath(cone)
      // The one hard shade, down the cone's right side.
      ..drawPath(
        Path()
          ..moveTo(168, 70)
          ..cubicTo(160, 110, 150, 145, 136, 180)
          ..lineTo(214, 180)
          ..lineTo(214, 70)
          ..close(),
        fill(dark),
      )
      ..restore()
      ..drawPath(cone, stroke(line));
    inked(canvas, wobble(Path()..addOval(_rim), 31), color, line);
    canvas.drawOval(
      // The coffee bed inside the rim.
      Rect.fromCenter(center: const Offset(120, 71), width: 140, height: 22),
      fill(DialInColors.roast),
    );
    inked(canvas, wobble(_drop, 37), DialInColors.espresso, line * 0.8);
  }

  @override
  bool shouldRepaint(_DripperPainter old) =>
      old.color != color || old.ink != ink || old.shadow != shadow;
}

/// Taste & Fix's 3 × 3 grid: sour, balanced and bitter columns, the sweet
/// spot ticked.
class _TasteGridPainter extends _C4Painter {
  const _TasteGridPainter({required super.ink, super.shadow});

  static const List<Color> _cells = [
    DialInColors.yellow, DialInColors.latte, DialInColors.bitter, //
    DialInColors.lime, DialInColors.orange, DialInColors.bitter,
    DialInColors.lime, DialInColors.latte, DialInColors.roast,
  ];

  static const _cell = 60.0;
  static const _gap = 10.0;
  static const _origin = 16.0;

  @override
  void draw(Canvas canvas, double line) {
    for (var i = 0; i < 9; i++) {
      final at = Offset(
        _origin + (i % 3) * (_cell + _gap),
        _origin + (i ~/ 3) * (_cell + _gap),
      );
      final cell = wobble(
        Path()..addRRect(
          RRect.fromRectAndRadius(
            at & const Size.square(_cell),
            const Radius.circular(14),
          ),
        ),
        19 + i,
      );
      if (shadow) canvas.drawPath(cell.shift(const Offset(5, 5)), shade);
      inked(canvas, cell, _cells[i], line * 0.85);
      canvas.drawPath(
        Path()
          ..moveTo(at.dx + 12, at.dy + 26)
          ..cubicTo(
            at.dx + 13,
            at.dy + 17,
            at.dx + 17,
            at.dy + 13,
            at.dx + 26,
            at.dy + 12,
          ),
        swash(line * 0.8, opacity: 0.75),
      );
    }
    const m = Offset(_origin + _cell + _gap, _origin + _cell + _gap);
    canvas.drawPath(
      Path()
        ..moveTo(m.dx + 15, m.dy + 31)
        ..lineTo(m.dx + 26, m.dy + 43)
        ..lineTo(m.dx + 46, m.dy + 18),
      stroke(line * 1.3),
    );
  }
}
