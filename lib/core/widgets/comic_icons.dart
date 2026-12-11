import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:dial_in/core/widgets/ink_line.dart';
import 'package:flutter/material.dart';

/// The four symbols of the C4 hand-inked style (docs/adr/0014): flat fills
/// with one hard shade, a wobbly ink outline and a white swash, no
/// shadow. Each is drawn on a 240 × 240 grid (the design canvas's units) and
/// scaled to fit.
enum ComicIconKind { bean, dial, cup, tasteGrid }

class ComicIcon extends StatelessWidget {
  const ComicIcon(
    this.kind, {
    this.size = 56,
    this.color,
    this.semanticLabel,
    this.pour,
    super.key,
  });

  final ComicIconKind kind;
  final double size;

  /// Cup only: a coffee stream poured from this far (logical pixels) above
  /// the icon's top into the cup, with a little splash. The Home tile pours
  /// from its top edge.
  final double? pour;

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
      ),
      ComicIconKind.dial => _DialIconPainter(
        color: color ?? DialInColors.yellow,
        ink: ink,
      ),
      ComicIconKind.cup => _CupPainter(
        color: color ?? DialInColors.cup,
        ink: ink,
        pour: pour == null || !size.isFinite ? null : pour! * 240 / size,
      ),
      ComicIconKind.tasteGrid => _TasteGridPainter(ink: ink),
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
  const _C4Painter({required this.ink});

  final Color ink;

  static const _grid = 240.0;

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
    draw(canvas, line);
    canvas.restore();
  }

  void draw(Canvas canvas, double line);

  /// [shape] with a hand-inked wobble, about a pixel at 56 px.
  Path wobble(Path shape, int seed) =>
      inkWobble(shape, amplitude: 1.6, seed: seed);

  Paint fill(Color color) => Paint()..color = color;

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
  bool shouldRepaint(covariant _C4Painter old) => old.ink != ink;
}

/// A coffee bean with its crease and one hard shade. Also used on the roast
/// spectrum and for photo-less beans, so [color] is the roast colour.
class BeanPainter extends _C4Painter {
  const BeanPainter({required this.color, required super.ink});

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
  bool shouldRepaint(BeanPainter old) => old.color != color || old.ink != ink;
}

/// The grinder dial from above: cream face with ticks, a [color] cap and the
/// orange marker at the front.
class _DialIconPainter extends _C4Painter {
  const _DialIconPainter({required this.color, required super.ink});

  final Color color;

  static const _c = Offset(120, 104);
  static const _r = 86.0;
  static const _capR = 36.0;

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
      Rect.fromCircle(center: _c, radius: _capR + 12),
      math.pi * 1.1,
      math.pi * 0.32,
      false,
      swash(line * 1.1),
    );
    final cap = wobble(
      Path()..addOval(Rect.fromCircle(center: _c, radius: _capR)),
      7,
    );
    inked(canvas, cap, color, line);
    canvas.drawArc(
      Rect.fromCircle(center: _c, radius: _capR - 12),
      math.pi * 1.08,
      math.pi * 0.4,
      false,
      swash(line, opacity: 0.9),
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
      old.color != color || old.ink != ink;
}

/// A round cup of coffee on a saucer; with [pour], a stream of coffee falls
/// into it from above and splashes.
class _CupPainter extends _C4Painter {
  const _CupPainter({required this.color, required super.ink, this.pour});

  final Color color;

  /// Height of the stream above the icon box, in grid units.
  final double? pour;

  static const _dy = -24.0;
  static const _surface = Offset(116, 107);
  static const _impact = Offset(124, 106);

  @override
  void draw(Canvas canvas, double line) {
    canvas
      ..save()
      ..translate(-4, _dy);
    final saucer = wobble(
      Path()..addOval(
        Rect.fromCenter(center: const Offset(118, 204), width: 192, height: 36),
      ),
      11,
    );
    inked(canvas, saucer, color, line);
    final handle = Path()
      ..moveTo(180, 124)
      ..cubicTo(214, 116, 222, 160, 176, 166);
    canvas
      ..drawPath(handle, stroke(line + 17))
      ..drawPath(handle, stroke(17, color));
    final body = wobble(
      Path()
        ..moveTo(46, 104)
        ..cubicTo(46, 170, 78, 198, 116, 198)
        ..cubicTo(154, 198, 186, 170, 186, 104)
        ..close(),
      13,
    );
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
    final rim = wobble(
      Path()..addOval(
        Rect.fromCenter(center: const Offset(116, 104), width: 140, height: 36),
      ),
      17,
    );
    inked(canvas, rim, DialInColors.dialFace, line);
    final coffee = Rect.fromCenter(center: _surface, width: 112, height: 21);
    canvas
      ..drawOval(coffee, fill(DialInColors.espresso))
      ..drawPath(
        Path()
          ..moveTo(62, 128)
          ..cubicTo(66, 152, 78, 170, 96, 180),
        swash(line * 1.2),
      );
    final top = pour;
    if (top == null) {
      canvas.drawPath(
        Path()
          ..moveTo(92, 104)
          ..cubicTo(100, 100, 112, 99, 124, 100),
        stroke(line * 0.8, DialInColors.latte),
      );
    } else {
      _pour(canvas, coffee, -_dy - top, line);
    }
    canvas.restore();
  }

  /// The stream from [from] (y, grid units) down to the coffee, a ripple
  /// round where it lands and three drops thrown up.
  void _pour(Canvas canvas, Rect coffee, double from, double line) {
    canvas
      ..save()
      ..clipPath(Path()..addOval(coffee))
      ..drawOval(
        Rect.fromCenter(
          center: _impact + const Offset(0, 2),
          width: 54,
          height: 10,
        ),
        stroke(line * 0.8, DialInColors.latte),
      )
      ..restore();
    final x = _impact.dx;
    final stream = wobble(
      Path()
        ..moveTo(x - 11, from)
        ..lineTo(x + 11, from)
        ..cubicTo(x + 10, from + 40, x + 7, 80, x + 8, _impact.dy + 8)
        ..lineTo(x - 8, _impact.dy + 8)
        ..cubicTo(x - 7, 80, x - 10, from + 40, x - 11, from)
        ..close(),
      23,
    );
    // Cut where it meets the coffee, so it runs into the cup.
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(x - 40, from - 40, x + 40, _impact.dy - 1))
      ..drawPath(stream, fill(DialInColors.espresso))
      ..drawPath(stream, stroke(line))
      ..restore()
      ..drawLine(
        Offset(x - 4, from + 6),
        Offset(x - 3, _impact.dy - 18),
        stroke(line * 0.7, DialInColors.latte),
      );
    for (final (at, r) in const [
      (Offset(100, 90), 7.0),
      (Offset(150, 88), 6.0),
      (Offset(140, 72), 4.5),
    ]) {
      final drop = Path()..addOval(Rect.fromCircle(center: at, radius: r));
      canvas
        ..drawPath(drop, fill(DialInColors.espresso))
        ..drawPath(drop, stroke(line * 0.7));
    }
  }

  @override
  bool shouldRepaint(_CupPainter old) =>
      old.color != color || old.ink != ink || old.pour != pour;
}

/// Taste & Fix's 3 × 3 grid: sour, balanced and bitter columns, the sweet
/// spot ticked.
class _TasteGridPainter extends _C4Painter {
  const _TasteGridPainter({required super.ink});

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
