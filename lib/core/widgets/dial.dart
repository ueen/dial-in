import 'dart:async';
import 'dart:math' as math;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

/// A recorded value drawn on the face as a dot. Marks with the same [ring]
/// share a colour band and a range arc, so many of them read like a
/// shotgun pattern that shows where a method usually sits.
@immutable
class DialMark {
  const DialMark(this.value, {required this.color, this.ring = 0});

  final int value;
  final Color color;

  /// 0 = inner band, 1 = outer band.
  final int ring;

  @override
  bool operator ==(Object other) =>
      other is DialMark &&
      other.value == value &&
      other.color == color &&
      other.ring == ring;

  @override
  int get hashCode => Object.hash(value, color, ring);
}

/// The grinder wheel: a big rotatable, knurled dial that snaps to clicks.
///
/// The value is a signed number of **clicks**. [clicksPerTurn] clicks make a
/// full turn; every [clicksPerLabel]-th click gets a printed number from
/// [labelFor] (given the label index within one turn), the clicks in between
/// get small ticks. The pointer is fixed at the top; the face rotates.
class Dial extends StatefulWidget {
  const Dial({
    required this.value,
    required this.clicksPerTurn,
    required this.clicksPerLabel,
    required this.labelFor,
    required this.onChanged,
    this.minValue,
    this.maxValue,
    this.ghostValue,
    this.marks = const [],
    this.capColor = DialInColors.yellow,
    this.semanticLabel,
    this.semanticValueFor,
    super.key,
  }) : assert(clicksPerTurn > 0, 'clicksPerTurn must be positive'),
       assert(clicksPerLabel > 0, 'clicksPerLabel must be positive');

  final int value;
  final int clicksPerTurn;
  final int clicksPerLabel;
  final String Function(int labelIndex) labelFor;

  /// Called once per click while dragging or flinging. `null` = read-only.
  final ValueChanged<int>? onChanged;
  final int? minValue;
  final int? maxValue;

  /// A suggested setting, shown as a ghost marker on the face.
  final int? ghostValue;

  /// Recorded values, drawn as dots with a range arc per ring.
  final List<DialMark> marks;
  final Color capColor;
  final String? semanticLabel;

  /// Formats a click value for screen readers (e.g. "(1) 2.1").
  /// Defaults to the raw click count.
  final String Function(int value)? semanticValueFor;

  @override
  State<Dial> createState() => _DialState();
}

class _DialState extends State<Dial> with SingleTickerProviderStateMixin {
  /// Continuous position in clicks (fractional while dragging).
  late double _position = widget.value.toDouble();
  late final AnimationController _motion;
  Offset _center = Offset.zero;
  double _radius = 1;
  double? _lastAngle;

  double get _clickAngle => 2 * math.pi / widget.clicksPerTurn;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController.unbounded(vsync: this)
      ..addListener(_onMotionTick);
  }

  @override
  void didUpdateWidget(Dial old) {
    super.didUpdateWidget(old);
    final dragging = _lastAngle != null || _motion.isAnimating;
    if (!dragging && widget.value != _position.round()) {
      _position = widget.value.toDouble();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  double _clamp(double p) => p.clamp(
    (widget.minValue ?? -1 << 30).toDouble(),
    (widget.maxValue ?? 1 << 30).toDouble(),
  );

  void _moveTo(double position) {
    final before = _position.round();
    final next = _clamp(position);
    setState(() => _position = next);
    final after = next.round();
    if (after != before) {
      unawaited(HapticFeedback.selectionClick());
      widget.onChanged?.call(after);
    }
  }

  void _onMotionTick() => _moveTo(_motion.value);

  double _angleOf(Offset local) {
    final d = local - _center;
    return math.atan2(d.dy, d.dx);
  }

  void _onPanStart(DragStartDetails d) {
    _motion.stop();
    _lastAngle = _angleOf(d.localPosition);
  }

  void _onPanUpdate(DragUpdateDetails d) {
    final angle = _angleOf(d.localPosition);
    var delta = angle - _lastAngle!;
    if (delta > math.pi) delta -= 2 * math.pi;
    if (delta < -math.pi) delta += 2 * math.pi;
    _lastAngle = angle;
    // Turning the face clockwise brings lower numbers under the pointer.
    _moveTo(_position - delta / _clickAngle);
  }

  void _onPanEnd(DragEndDetails d) {
    _lastAngle = null;
    // Tangential speed around the centre → clicks per second.
    final r = d.localPosition - _center;
    final dist = r.distance;
    var clicksPerSecond = 0.0;
    if (dist > 8) {
      final v = d.velocity.pixelsPerSecond;
      final tangential = (r.dx * v.dy - r.dy * v.dx) / dist;
      clicksPerSecond = -(tangential / dist) / _clickAngle;
    }
    if (clicksPerSecond.abs() < 3) {
      _snap();
      return;
    }
    final sim = FrictionSimulation(0.02, _position, clicksPerSecond);
    _motion.value = _position;
    _motion.animateWith(sim).whenCompleteOrCancel(() {
      if (mounted && _lastAngle == null) _snap();
    });
  }

  void _snap() {
    final target = _clamp(_position.roundToDouble());
    _motion.value = _position;
    unawaited(
      _motion.animateWith(
        SpringSimulation(
          const SpringDescription(mass: 1, stiffness: 600, damping: 30),
          _position,
          target,
          0,
        ),
      ),
    );
  }

  void _step(int by) {
    _motion.stop();
    _moveTo(_position.roundToDouble() + by);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DialInTokens.of(context);
    final enabled = widget.onChanged != null;
    final format = widget.semanticValueFor ?? (v) => '$v';
    final v = widget.value;
    final canUp = enabled && (widget.maxValue == null || v < widget.maxValue!);
    final canDown =
        enabled && (widget.minValue == null || v > widget.minValue!);
    return Semantics(
      label: widget.semanticLabel,
      value: format(v),
      increasedValue: canUp ? format(v + 1) : null,
      decreasedValue: canDown ? format(v - 1) : null,
      onIncrease: canUp ? () => _step(1) : null,
      onDecrease: canDown ? () => _step(-1) : null,
      slider: true,
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final side = constraints.biggest.shortestSide;
            _center = Offset(side / 2, side / 2);
            _radius = side / 2;
            return RawGestureDetector(
              excludeFromSemantics: true,
              gestures: {
                if (enabled)
                  _EagerPanRecognizer:
                      GestureRecognizerFactoryWithHandlers<_EagerPanRecognizer>(
                        () => _EagerPanRecognizer(debugOwner: this),
                        (r) => r
                          ..onStart = _onPanStart
                          ..onUpdate = _onPanUpdate
                          ..onEnd = _onPanEnd,
                      ),
              },
              child: CustomPaint(
                size: Size.square(side),
                painter: DialPainter(
                  position: _position,
                  clicksPerTurn: widget.clicksPerTurn,
                  clicksPerLabel: widget.clicksPerLabel,
                  labelFor: widget.labelFor,
                  ghost: widget.ghostValue,
                  marks: widget.marks,
                  capColor: widget.capColor,
                  ink: tokens.ink,
                  depth: tokens.depth,
                  radius: _radius,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Starts tracking on pointer down, so the wheel wins against a scroll view
/// it sits in: a finger on the dial always turns it.
class _EagerPanRecognizer extends PanGestureRecognizer {
  _EagerPanRecognizer({super.debugOwner});

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

/// Every how many numbers a label is printed, so at most about 12 fit on
/// one turn: 1, 2, 5, 10, 20, …
@visibleForTesting
int labelStride(int labelsPerTurn) {
  for (final s in const [1, 2, 5, 10, 20, 50]) {
    if (labelsPerTurn / s <= 12) return s;
  }
  return 100;
}

class DialPainter extends CustomPainter {
  DialPainter({
    required this.position,
    required this.clicksPerTurn,
    required this.clicksPerLabel,
    required this.labelFor,
    required this.ghost,
    required this.capColor,
    required this.ink,
    required this.depth,
    required this.radius,
    this.marks = const [],
  });

  final double position;
  final int clicksPerTurn;
  final int clicksPerLabel;
  final String Function(int labelIndex) labelFor;
  final int? ghost;
  final List<DialMark> marks;
  final Color capColor;
  final Color ink;
  final SurfaceDepth depth;
  final double radius;

  static const _teeth = 72;

  @override
  void paint(Canvas canvas, Size size) {
    final shadow = math.max(4, radius * 0.035).toDouble();
    final c = Offset(size.width / 2 - shadow / 2, size.height / 2 - shadow / 2);
    final outer = size.shortestSide / 2 - shadow / 2 - 2;
    final rimInner = outer * 0.84;
    final faceR = rimInner - 3;
    final stroke = math.max(2, outer * 0.018).toDouble();
    final ink = Paint()..color = this.ink;
    final outline = Paint()
      ..color = this.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeJoin = StrokeJoin.round;
    final faceAngle = -position * 2 * math.pi / clicksPerTurn;

    // Hard shadow, then the knurled rim (which rotates with the face).
    canvas
      ..drawCircle(c + Offset(shadow, shadow), outer, ink)
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(faceAngle);
    final rim = Path();
    for (var i = 0; i < _teeth; i++) {
      final a0 = i * 2 * math.pi / _teeth;
      final a1 = (i + 0.5) * 2 * math.pi / _teeth;
      final a2 = (i + 1) * 2 * math.pi / _teeth;
      final r0 = outer;
      final r1 = outer - outer * 0.035;
      if (i == 0) rim.moveTo(r0 * math.cos(a0), r0 * math.sin(a0));
      rim
        ..lineTo(r0 * math.cos(a1 - 0.02), r0 * math.sin(a1 - 0.02))
        ..lineTo(r1 * math.cos(a1 + 0.02), r1 * math.sin(a1 + 0.02))
        ..lineTo(r1 * math.cos(a2 - 0.02), r1 * math.sin(a2 - 0.02))
        ..lineTo(r0 * math.cos(a2), r0 * math.sin(a2));
    }
    rim.close();
    canvas.drawPath(
      rim,
      Paint()
        ..shader = SweepGradient(
          colors: const [
            DialInColors.metalLight,
            DialInColors.metalDark,
            DialInColors.metalMid,
            DialInColors.metalLight,
            DialInColors.metalDark,
            DialInColors.metalLight,
          ],
          transform: GradientRotation(-faceAngle),
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: outer)),
    );
    // Knurl grooves.
    final groove = Paint()
      ..color = this.ink.withValues(alpha: 0.35)
      ..strokeWidth = 1.2;
    for (var i = 0; i < _teeth; i++) {
      final a = (i + 0.25) * 2 * math.pi / _teeth;
      canvas.drawLine(
        Offset(math.cos(a), math.sin(a)) * (rimInner + 2),
        Offset(math.cos(a), math.sin(a)) * (outer - outer * 0.05),
        groove,
      );
    }
    canvas
      ..drawPath(rim, outline)
      ..drawCircle(Offset.zero, rimInner, outline);

    // Brushed metal face.
    final faceRect = Rect.fromCircle(center: Offset.zero, radius: faceR);
    canvas.drawCircle(
      Offset.zero,
      faceR,
      Paint()
        ..shader = SweepGradient(
          colors: const [
            DialInColors.metalLight,
            DialInColors.metalMid,
            Color(0xFFFFFFFF),
            DialInColors.metalMid,
            DialInColors.metalLight,
            DialInColors.metalMid,
            Color(0xFFFFFFFF),
            DialInColors.metalMid,
            DialInColors.metalLight,
          ],
          transform: GradientRotation(-faceAngle + math.pi / 8),
        ).createShader(faceRect),
    );
    if (depth == SurfaceDepth.glossy || depth == SurfaceDepth.rich) {
      final brush = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = Colors.white.withValues(alpha: 0.35);
      for (var r = faceR * 0.3; r < faceR; r += 3.2) {
        canvas.drawCircle(Offset.zero, r, brush);
      }
    }

    // Ticks and numbers. Dense scales (0–50) only print every n-th number.
    final labels = clicksPerTurn ~/ clicksPerLabel;
    final stride = labelStride(labels);
    final labelSize = math
        .max(12, faceR * (labels > 12 ? 0.12 : 0.15))
        .toDouble();
    for (var i = 0; i < clicksPerTurn; i++) {
      final a = i * 2 * math.pi / clicksPerTurn - math.pi / 2;
      final dir = Offset(math.cos(a), math.sin(a));
      final major = i % clicksPerLabel == 0;
      final printed = major && (i ~/ clicksPerLabel) % stride == 0;
      final tick = Paint()
        ..color = this.ink
        ..strokeWidth = major ? stroke * 1.4 : stroke * 0.8
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        dir * (faceR - 4),
        dir * (faceR - (major ? faceR * 0.13 : faceR * 0.07)),
        tick,
      );
      if (printed) {
        final tp = TextPainter(
          text: TextSpan(
            text: labelFor(i ~/ clicksPerLabel),
            style: TextStyle(
              fontFamily: DialInFonts.display,
              fontWeight: FontWeight.w800,
              fontSize: labelSize,
              color: this.ink,
              height: 1,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final pos = dir * (faceR * 0.70);
        canvas
          ..save()
          ..translate(pos.dx, pos.dy)
          ..rotate(a + math.pi / 2);
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
        canvas.restore();
      }
    }

    _paintMarks(canvas, faceR, stroke);

    // Ghost marker for the suggestion: a ring around both mark bands.
    if (ghost != null) {
      final a = ghost! * 2 * math.pi / clicksPerTurn - math.pi / 2;
      final p = Offset(math.cos(a), math.sin(a)) * (faceR * _ghostBand);
      final r = faceR * 0.085;
      canvas
        ..drawCircle(
          p,
          r,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.9)
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke * 2.6,
        )
        ..drawCircle(
          p,
          r,
          Paint()
            ..color = this.ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke * 1.1,
        );
    }

    canvas
      ..drawCircle(Offset.zero, faceR, outline)
      ..restore();

    // Glossy cap (does not rotate, so its highlight stays put).
    final capR = faceR * 0.36;
    final capRect = Rect.fromCircle(center: c, radius: capR);
    canvas
      ..drawCircle(c + Offset(shadow * 0.6, shadow * 0.6), capR, ink)
      ..drawCircle(
        c,
        capR,
        Paint()
          ..shader = (switch (depth) {
            SurfaceDepth.flat => LinearGradient(
              colors: [capColor, capColor],
            ),
            SurfaceDepth.satin => RadialGradient(
              center: const Alignment(-0.35, -0.45),
              radius: 1.1,
              colors: [
                Color.lerp(capColor, Colors.white, 0.25)!,
                capColor,
                capColor,
              ],
              stops: const [0, 0.5, 1],
            ),
            _ => RadialGradient(
              center: const Alignment(-0.35, -0.45),
              radius: 1.1,
              colors: [
                Color.lerp(capColor, Colors.white, 0.55)!,
                capColor,
                Color.lerp(capColor, Colors.black, 0.25)!,
              ],
              stops: const [0, 0.5, 1],
            ),
          }).createShader(capRect),
      );
    if (depth != SurfaceDepth.flat) {
      canvas.drawOval(
        Rect.fromCenter(
          center: c + Offset(-capR * 0.28, -capR * 0.42),
          width: capR * 0.9,
          height: capR * 0.42,
        ),
        Paint()
          ..color = Colors.white.withValues(
            alpha: depth == SurfaceDepth.satin ? 0.45 : 0.7,
          ),
      );
    }
    canvas.drawCircle(c, capR, outline);

    // Fixed pointer at the top.
    final tipY = c.dy - faceR + faceR * 0.16;
    final baseY = c.dy - outer - shadow * 0.2;
    final w = faceR * 0.10;
    final pointer = Path()
      ..moveTo(c.dx, tipY)
      ..lineTo(c.dx - w, baseY)
      ..lineTo(c.dx + w, baseY)
      ..close();
    canvas
      ..drawPath(pointer.shift(Offset(shadow * 0.6, shadow * 0.6)), ink)
      ..drawPath(pointer, Paint()..color = DialInColors.orange)
      ..drawPath(pointer, outline);
  }

  /// Radii of the mark bands and the ghost, as a share of the face.
  static const _bands = [0.47, 0.57];
  static const _ghostBand = 0.52;

  /// Range arc per ring, then the dots. Dots of equal value scatter across
  /// the band (deterministically) so repeated settings stay visible.
  void _paintMarks(Canvas canvas, double faceR, double stroke) {
    if (marks.isEmpty) return;
    final step = 2 * math.pi / clicksPerTurn;
    for (var ring = 0; ring < _bands.length; ring++) {
      final inRing = [
        for (final m in marks)
          if (m.ring == ring) m,
      ];
      if (inRing.isEmpty) continue;
      final r = faceR * _bands[ring];
      final values = inRing.map((m) => m.value).toList()..sort();
      final span = values.last - values.first;
      if (span > 0 && span < clicksPerTurn) {
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: r),
          values.first * step - math.pi / 2,
          span * step,
          false,
          Paint()
            ..color = inRing.first.color.withValues(alpha: 0.38)
            ..style = PaintingStyle.stroke
            ..strokeWidth = faceR * 0.085
            ..strokeCap = StrokeCap.round,
        );
      }
      final seen = <int, int>{};
      for (final m in inRing) {
        final nth = seen[m.value] = (seen[m.value] ?? -1) + 1;
        final a = m.value * step - math.pi / 2;
        final p =
            Offset(math.cos(a), math.sin(a)) * (r + _scatter(nth) * faceR);
        final dot = faceR * 0.036;
        canvas
          ..drawCircle(p, dot, Paint()..color = m.color)
          ..drawCircle(
            p,
            dot,
            Paint()
              ..color = ink
              ..style = PaintingStyle.stroke
              ..strokeWidth = stroke * 0.55,
          );
      }
    }
  }

  /// Radial offset of the n-th dot on the same value: 0, +, −, ++, −−, …
  static double _scatter(int nth) {
    if (nth == 0) return 0;
    final k = (nth + 1) ~/ 2;
    final side = nth.isOdd ? 1 : -1;
    return side * math.min(k * 0.02, 0.04) + (k > 2 ? side * 0.005 : 0);
  }

  @override
  bool shouldRepaint(DialPainter old) =>
      old.position != position ||
      old.clicksPerTurn != clicksPerTurn ||
      old.clicksPerLabel != clicksPerLabel ||
      old.ghost != ghost ||
      !listEquals(old.marks, marks) ||
      old.capColor != capColor ||
      old.ink != ink ||
      old.depth != depth ||
      old.radius != radius;
}
