import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/ink_line.dart';
import 'package:flutter/material.dart';

/// The Dial In logo: a tilted cup whose crema is a grinder dial, with a
/// yellow cap, the orange marker and one curled heat line (the design
/// canvas's "C4 · Flat, hand-inked" logo without its saucer, the curl from
/// C2; docs/adr/0014). Only the app icon and the home mark use it; the Brew
/// symbol is its own drawing (`ComicIconKind.cup`).
class DialCupLogo extends StatelessWidget {
  const DialCupLogo({
    this.size = 56,
    this.semanticLabel,
    this.tilted = false,
    super.key,
  });

  final double size;
  final String? semanticLabel;

  /// The launcher's cup, leaning back by 6°; in the app it stands straight.
  final bool tilted;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    image: semanticLabel != null,
    excludeSemantics: true,
    child: CustomPaint(
      size: Size.square(size),
      painter: DialCupLogoPainter(tilted: tilted),
    ),
  );
}

/// Draws the logo on a 240-unit grid, scaled to fit, on a clear background.
class DialCupLogoPainter extends CustomPainter {
  const DialCupLogoPainter({this.tilted = false});

  /// The cup leans back by 6° (the launcher icon).
  final bool tilted;

  static const _grid = 240.0;
  static const Color _ink = DialInColors.ink;

  // Where the drawing sits. Tilted (the launcher), the cup and the curl
  // span about x 47–225 and y −20–184 in the canvas's units; straight, the
  // curl sits lower and the drawing spans x 48–230, y −15–186. Centre that.
  static const _tiltedFit = 1.02;
  static const Offset _tiltedCentre = Offset(136, 82);
  static const _straightFit = 1.13;
  static const Offset _straightCentre = Offset(139, 85.5);
  double get _fit => tilted ? _tiltedFit : _straightFit;
  Offset get _centre => tilted ? _tiltedCentre : _straightCentre;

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

  static final _capSide = Path()
    ..moveTo(101, 92)
    ..lineTo(101, 97)
    ..arcToPoint(
      const Offset(139, 97),
      radius: const Radius.elliptical(19, 12),
      clockwise: false,
    )
    ..lineTo(139, 92)
    ..close();

  static final _marker = Path()
    ..moveTo(120, 140)
    ..lineTo(109, 157)
    ..lineTo(131, 157)
    ..close();

  /// C2's heat line: a wave that rises into a small curl, moved over the
  /// rim's left half.
  static final _curl = Path()
    ..moveTo(150, 62)
    ..cubicTo(140, 48, 160, 42, 150, 28)
    ..cubicTo(146, 22, 152, 16, 158, 18)
    ..cubicTo(163, 20, 162, 27, 157, 27);

  static Float64List _place(double x, double y, double scale) =>
      (Matrix4.identity()
            ..translateByDouble(x, y, 0, 1)
            ..scaleByDouble(scale, scale, 1, 1)
            ..translateByDouble(-150, -62, 0, 1))
          .storage;

  static final Path _tiltedCurl = _curl.transform(_place(106, 38, 1.3));
  static final Path _straightCurl = _curl.transform(_place(104, 41, 1.15));

  // The launcher's line; a calmer one in the app, as the app's ink.
  Path _wobble(Path p, int seed) =>
      inkWobble(p, amplitude: tilted ? 1.6 : 1.1, seed: seed);

  static Rect _oval(double cx, double cy, double rx, double ry) =>
      Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2);

  static Paint _fill(Color color) => Paint()..color = color;

  static Paint _stroke(double width, [Color color = _ink]) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    if (side <= 0) return;
    final k = side / _grid;
    // The canvas's 4-unit line, never thinner than 2 px on screen.
    final line = math.max(4, 2 / k / _fit).toDouble();
    final fine = math.max(3, 1.5 / k / _fit).toDouble();
    canvas
      ..save()
      ..translate((size.width - side) / 2, (size.height - side) / 2)
      ..scale(k)
      ..translate(120, 120)
      ..scale(_fit)
      ..translate(-_centre.dx, -_centre.dy);
    _cup(canvas, line, fine, k);
    canvas
      ..drawPath(
        _wobble(tilted ? _tiltedCurl : _straightCurl, 23),
        _stroke(line * 1.15, _ink.withValues(alpha: 0.85)),
      )
      ..restore();
  }

  void _cup(Canvas canvas, double line, double fine, double k) {
    canvas.save();
    if (tilted) {
      canvas
        ..translate(120, 120)
        ..rotate(-6 * math.pi / 180)
        ..translate(-120, -120);
    }
    final body = _wobble(_body, 4)..fillType = PathFillType.evenOdd;
    final rim = _wobble(Path()..addOval(_oval(120, 88, 70, 46)), 5);
    final crema = _wobble(Path()..addOval(_oval(120, 99, 51, 29)), 6);
    final cap = _oval(120, 92, 19, 12);
    canvas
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
      ..drawPath(body, _stroke(line))
      ..drawPath(rim, _fill(DialInColors.dialFace))
      ..drawPath(rim, _stroke(line))
      ..drawOval(_oval(120, 97, 60, 35), _fill(DialInColors.espresso))
      ..drawPath(
        crema,
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(110, 90),
            64,
            const [Color(0xFFEFC68C), DialInColors.latte, Color(0xFFC58D55)],
            const [0, 0.6, 1],
          ),
      )
      ..drawPath(crema, _stroke(fine));
    // 20 ticks round the crema, long at the cardinal points.
    final ticks = _stroke(
      math.max(2.6, 1 / k / _fit),
      DialInColors.paper,
    );
    for (var i = 0; i < 20; i++) {
      final a = 2 * math.pi * i / 20;
      final d = Offset(math.cos(a), math.sin(a));
      final long = i % 5 == 0;
      final from = long ? 0.6 : 0.74;
      canvas.drawLine(
        Offset(120 + d.dx * 51 * from, 99 + d.dy * 29 * from),
        Offset(120 + d.dx * 51 * 0.92, 99 + d.dy * 29 * 0.92),
        ticks,
      );
    }
    canvas
      ..drawOval(
        _oval(128, 104, 20, 11),
        _fill(DialInColors.espresso.withValues(alpha: 0.45)),
      )
      ..drawPath(_capSide, _fill(const Color(0xFFDBA23A)))
      ..drawPath(_capSide, _stroke(fine))
      ..drawOval(cap, _fill(DialInColors.yellow))
      ..drawOval(cap, _stroke(fine))
      ..drawPath(
        Path()
          ..moveTo(108, 88)
          ..cubicTo(112, 84, 120, 83, 126, 84),
        _stroke(fine, Colors.white),
      )
      ..drawPath(_marker, _fill(DialInColors.orange))
      ..drawPath(_marker, _stroke(fine))
      ..restore();
  }

  @override
  bool shouldRepaint(DialCupLogoPainter old) => old.tilted != tilted;
}
