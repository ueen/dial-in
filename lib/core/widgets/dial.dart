import 'dart:async';
import 'dart:math' as math;

import 'package:dial_in/core/haptics.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:dial_in/core/widgets/ink_line.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// A recorded value drawn on the face as a dot. Marks with the same [ring]
/// share a colour band and a range arc, so many of them read like a
/// shotgun pattern that shows where a method usually sits.
@immutable
class DialMark {
  const DialMark(
    this.value, {
    required this.color,
    this.ring = 0,
    this.faded = false,
  });

  final int value;
  final Color color;

  /// 0 = inner band, 1 = outer band.
  final int ring;

  /// A stray far off the rest: drawn pale, left out of the range arc.
  final bool faded;

  @override
  bool operator ==(Object other) =>
      other is DialMark &&
      other.value == value &&
      other.color == color &&
      other.ring == ring &&
      other.faded == faded;

  @override
  int get hashCode => Object.hash(value, color, ring, faded);
}

/// Which way the wheel turns, seen from the front.
enum TurnDirection { clockwise, counterclockwise }

/// The grinder wheel: a big rotatable, knurled dial that snaps to clicks.
///
/// [clicksPerTurn] clicks make a full turn; every [clicksPerLabel]-th click
/// gets a printed number from [labelFor] (given the label index within one
/// turn), the clicks in between get small ticks. The pointer is fixed at
/// the bottom, where it sits on most grinders; the face rotates.
///
/// Values (and [minValue], [maxValue], [ghostValue], [marks]) are signed
/// **ticks**, [ticksPerClick] per click. A [continuous] wheel stops on any
/// tick; otherwise it snaps to clicks. Clicks are magnetic: the wheel holds
/// on a click for a bit before it follows the finger on. Haptics fire on
/// every click.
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
    this.ticksPerClick = 1,
    this.continuous = false,
    this.finerTurn,
    this.finerLabel,
    this.onCapTap,
    this.onGhostTap,
    this.capTapHint,
    this.semanticLabel,
    this.semanticValueFor,
    super.key,
  }) : assert(clicksPerTurn > 0, 'clicksPerTurn must be positive'),
       assert(clicksPerLabel > 0, 'clicksPerLabel must be positive'),
       assert(ticksPerClick > 0, 'ticksPerClick must be positive');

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

  /// Resolution of the value: ticks per click.
  final int ticksPerClick;

  /// Stops between clicks instead of snapping to them.
  final bool continuous;

  /// Draws a curved arrow on the cap showing which way grinds finer.
  final TurnDirection? finerTurn;

  /// Printed under the [finerTurn] arrow.
  final String? finerLabel;

  /// A tap on the cap in the middle (e.g. back to the last setting).
  final VoidCallback? onCapTap;

  /// A tap on the [ghostValue] ring (e.g. turn there).
  final VoidCallback? onGhostTap;

  /// What a tap on the cap does, for screen readers.
  final String? capTapHint;
  final String? semanticLabel;

  /// Formats a value for screen readers (e.g. "(1) 2.1").
  /// Defaults to the raw value.
  final String Function(int value)? semanticValueFor;

  @override
  State<Dial> createState() => _DialState();
}

class _DialState extends State<Dial> with TickerProviderStateMixin {
  /// Position in clicks (fractional while dragging, or between clicks on
  /// a continuous wheel).
  ///
  /// This is where the finger put it; the wheel shows [_magnet] of it.
  late double _position = _unmagnet(_clicksOf(widget.value));
  late final AnimationController _motion;

  /// Spins the wheel to a value set from outside (a reset or a
  /// suggestion): fast, easing out, through every click on the way.
  late final AnimationController _spin;
  double _spinFrom = 0;
  double _spinTo = 0;
  Offset _center = Offset.zero;
  double _radius = 1;
  double? _lastAngle;

  /// Where a finger went down on the cap, for [Dial.onCapTap].
  Offset? _capDown;

  /// Where a finger went down on the ghost ring, for [Dial.onGhostTap].
  Offset? _ghostDown;

  /// How far the cap is pushed in (0–1): it sinks into its shadow under
  /// the finger, like a button.
  late final AnimationController _press;

  double get _clickAngle => 2 * math.pi / widget.clicksPerTurn;

  double _clicksOf(int ticks) => ticks / widget.ticksPerClick;

  /// How far past a click (in clicks) the wheel holds on to it.
  static const _hold = 0.15;

  /// The shown position for a finger position: it sticks to a click while
  /// within [_hold] of it and catches up in between, so clicks feel
  /// magnetic without the wheel ever jumping.
  static double _magnet(double p) {
    final base = p.floorToDouble();
    final f = p - base;
    if (f <= _hold) return base;
    if (f >= 1 - _hold) return base + 1;
    return base + (f - _hold) / (1 - 2 * _hold);
  }

  /// Inverse of [_magnet] (a click maps to itself).
  static double _unmagnet(double m) {
    final base = m.floorToDouble();
    final f = m - base;
    return f == 0 ? base : base + _hold + f * (1 - 2 * _hold);
  }

  /// The value at a finger position: the nearest tick of the shown
  /// position, or click when stepped.
  int _valueAt(double position) {
    final m = _magnet(position);
    return widget.continuous
        ? (m * widget.ticksPerClick).round()
        : m.round() * widget.ticksPerClick;
  }

  @override
  void initState() {
    super.initState();
    _motion = AnimationController.unbounded(vsync: this)
      ..addListener(_onMotionTick);
    _spin = AnimationController(vsync: this)..addListener(_onSpinTick);
    _press = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 70),
      reverseDuration: const Duration(milliseconds: 180),
    )..addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(Dial old) {
    super.didUpdateWidget(old);
    final dragging = _lastAngle != null || _motion.isAnimating;
    if (!dragging && widget.value != _valueAt(_position)) {
      _spinToValue(widget.value);
    }
  }

  /// Turns the shown wheel from where it is to [value], so the face
  /// visibly travels there instead of jumping.
  void _spinToValue(int value) {
    _spinFrom = _magnet(_position);
    _spinTo = _clicksOf(value);
    final clicks = (_spinTo - _spinFrom).abs();
    // About a fifth of a second for a click, never more than 0.6 s.
    final ms = (180 + 45 * math.sqrt(clicks)).clamp(180, 600).round();
    _spin
      ..duration = Duration(milliseconds: ms)
      ..stop();
    unawaited(_spin.forward(from: 0));
  }

  void _onSpinTick() {
    final t = Curves.easeOutCubic.transform(_spin.value);
    _moveTo(_unmagnet(_spinFrom + (_spinTo - _spinFrom) * t));
  }

  @override
  void dispose() {
    _motion.dispose();
    _spin.dispose();
    _press.dispose();
    super.dispose();
  }

  double _clamp(double p) => p.clamp(
    widget.minValue == null ? -1e9 : _unmagnet(_clicksOf(widget.minValue!)),
    widget.maxValue == null ? 1e9 : _unmagnet(_clicksOf(widget.maxValue!)),
  );

  void _moveTo(double position) {
    final before = _valueAt(_position);
    final next = _clamp(position);
    setState(() => _position = next);
    final after = _valueAt(next);
    if (after == before) return;
    // A detent is felt when the wheel lands on a click.
    if (after % widget.ticksPerClick == 0) {
      Haptics.tick();
    }
    widget.onChanged?.call(after);
  }

  void _onMotionTick() => _moveTo(_motion.value);

  double _angleOf(Offset local) {
    final d = local - _center;
    return math.atan2(d.dy, d.dx);
  }

  void _onPanStart(DragStartDetails d) {
    _motion.stop();
    _spin.stop();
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
    if (clicksPerSecond.abs() < 2) {
      _snap();
      return;
    }
    // Low friction, so a flick lets the wheel run on like a real one.
    final sim = FrictionSimulation(0.12, _position, clicksPerSecond);
    _motion.value = _position;
    _motion.animateWith(sim).whenCompleteOrCancel(() {
      if (mounted && _lastAngle == null) _snap();
    });
  }

  void _snap() {
    final target = _clamp(_unmagnet(_clicksOf(_valueAt(_position))));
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

  /// Whether [local] is on the ghost ring (with a finger-sized margin).
  bool _onGhost(Offset local) {
    final ghost = widget.ghostValue;
    if (ghost == null || widget.onGhostTap == null) return false;
    final side = _radius * 2;
    final (:center, :ring) = DialPainter.ghostAt(
      size: Size.square(side),
      radius: _radius,
      position: _magnet(_position),
      ghost: _clicksOf(ghost),
      clicksPerTurn: widget.clicksPerTurn,
    );
    return (local - center).distance < math.max(24, ring * 2);
  }

  void _onPointerDown(PointerDownEvent e) {
    final onCap =
        widget.onCapTap != null &&
        (e.localPosition - _center).distance < _radius * 0.32;
    _capDown = onCap ? e.localPosition : null;
    if (onCap) unawaited(_press.forward());
    _ghostDown = !onCap && _onGhost(e.localPosition) ? e.localPosition : null;
  }

  void _onPointerMove(PointerMoveEvent e) {
    final down = _capDown;
    if (down != null && (e.localPosition - down).distance > kTouchSlop) {
      _releaseCap();
    }
    final ghostDown = _ghostDown;
    if (ghostDown != null &&
        (e.localPosition - ghostDown).distance > kTouchSlop) {
      _ghostDown = null;
    }
  }

  void _releaseCap() {
    _capDown = null;
    unawaited(_press.reverse());
  }

  void _onPointerUp(PointerUpEvent e) {
    final ghostDown = _ghostDown;
    _ghostDown = null;
    if (ghostDown != null &&
        (e.localPosition - ghostDown).distance <= kTouchSlop) {
      Haptics.press();
      widget.onGhostTap?.call();
      return;
    }
    final down = _capDown;
    if (down == null) return;
    _capDown = null;
    if ((e.localPosition - down).distance > kTouchSlop) {
      unawaited(_press.reverse());
      return;
    }
    Haptics.press();
    widget.onCapTap?.call();
    // A quick tap still shows the full click: all the way in, then out.
    unawaited(
      _press.forward().whenComplete(() {
        if (mounted) unawaited(_press.reverse());
      }),
    );
  }

  /// One click up or down (screen readers), from the click the wheel is on.
  void _step(int by) {
    _motion.stop();
    _spin.stop();
    final m = _magnet(_position);
    final from = by > 0 ? m.floorToDouble() : m.ceilToDouble();
    _moveTo(_unmagnet(from + by));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DialInTokens.of(context);
    final enabled = widget.onChanged != null;
    final format = widget.semanticValueFor ?? (v) => '$v';
    final v = widget.value;
    final tpc = widget.ticksPerClick;
    final canUp = enabled && (widget.maxValue == null || v < widget.maxValue!);
    final canDown =
        enabled && (widget.minValue == null || v > widget.minValue!);
    // The click above / below, where the screen reader's steps land.
    final up = ((v / tpc).floor() + 1) * tpc;
    final down = ((v / tpc).ceil() - 1) * tpc;
    return Semantics(
      label: widget.semanticLabel,
      value: format(v),
      increasedValue: canUp ? format(up) : null,
      decreasedValue: canDown ? format(down) : null,
      onIncrease: canUp ? () => _step(1) : null,
      onDecrease: canDown ? () => _step(-1) : null,
      slider: true,
      hint: widget.onCapTap == null ? null : widget.capTapHint,
      onTap: widget.onCapTap,
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final side = constraints.biggest.shortestSide;
            _center = Offset(side / 2, side / 2);
            _radius = side / 2;
            final wheel = RawGestureDetector(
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
                isComplex: true,
                willChange: true,
                painter: DialPainter(
                  position: _magnet(_position),
                  clicksPerTurn: widget.clicksPerTurn,
                  clicksPerLabel: widget.clicksPerLabel,
                  labelFor: widget.labelFor,
                  ghost: widget.ghostValue == null
                      ? null
                      : _clicksOf(widget.ghostValue!),
                  marks: [
                    for (final m in widget.marks)
                      (
                        value: _clicksOf(m.value),
                        color: m.color,
                        ring: m.ring,
                        faded: m.faded,
                      ),
                  ],
                  capColor: widget.capColor,
                  finerTurn: widget.finerTurn,
                  finerLabel: widget.finerLabel,
                  capPress: _press.value,
                  ink: tokens.ink,
                  depth: tokens.depth,
                  radius: _radius,
                ),
              ),
            );
            if (widget.onCapTap == null && widget.onGhostTap == null) {
              return RepaintBoundary(child: wheel);
            }
            return Listener(
              onPointerDown: _onPointerDown,
              onPointerMove: _onPointerMove,
              onPointerUp: _onPointerUp,
              onPointerCancel: (_) {
                _ghostDown = null;
                _releaseCap();
              },
              child: RepaintBoundary(child: wheel),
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

/// A [DialMark] in clicks, as the painter draws it.
typedef PaintedMark = ({double value, Color color, int ring, bool faded});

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
    this.finerTurn,
    this.finerLabel,
    this.capPress = 0,
  });

  /// In clicks, like [ghost] and [marks].
  final double position;
  final int clicksPerTurn;
  final int clicksPerLabel;
  final String Function(int labelIndex) labelFor;
  final double? ghost;
  final List<PaintedMark> marks;
  final TurnDirection? finerTurn;
  final String? finerLabel;

  /// How far the cap is pushed in, 0–1.
  final double capPress;
  final Color capColor;
  final Color ink;
  final SurfaceDepth depth;
  final double radius;

  static const _teeth = 72;

  /// Laid-out numbers, so a spinning wheel does not lay them out again on
  /// every frame.
  static final _labels = <(String, double, Color), TextPainter>{};

  static TextPainter _label(String text, double size, Color color) {
    final key = (text, size, color);
    final cached = _labels[key];
    if (cached != null) return cached;
    if (_labels.length > 200) {
      for (final tp in _labels.values) {
        tp.dispose();
      }
      _labels.clear();
    }
    return _labels[key] = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: DialInFonts.display,
          fontWeight: FontWeight.w800,
          fontSize: size,
          color: color,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  /// Where value 0 sits on the face before it turns: at the bottom, under
  /// the pointer.
  static const double _zero = math.pi / 2;

  /// Where the ghost ring sits on screen (centre and ring radius), so the
  /// wheel can tell a tap on it.
  static ({Offset center, double ring}) ghostAt({
    required Size size,
    required double radius,
    required double position,
    required double ghost,
    required int clicksPerTurn,
  }) {
    final shadow = math.max(4, radius * 0.035).toDouble();
    final c = Offset(size.width / 2 - shadow / 2, size.height / 2 - shadow / 2);
    final outer = size.shortestSide / 2 - shadow / 2 - 2;
    final faceR = outer * 0.84 - 3;
    final a = (ghost - position) * 2 * math.pi / clicksPerTurn + _zero;
    return (
      center: c + Offset(math.cos(a), math.sin(a)) * (faceR * _ghostBand),
      ring: faceR * 0.085,
    );
  }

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
    final inked = depth == SurfaceDepth.inked;

    // Hard shadow, then the knurled rim (which rotates with the face).
    if (inked) {
      canvas.drawPath(
        _inkCircle(outer, 1).shift(c + Offset(shadow, shadow)),
        ink,
      );
    } else {
      canvas.drawCircle(c + Offset(shadow, shadow), outer, ink);
    }
    canvas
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
    if (inked) {
      // C4: flat metal with one hard shade that stays bottom right while
      // the wheel turns.
      canvas
        ..drawPath(rim, Paint()..color = DialInColors.metalMid)
        ..save()
        ..clipPath(rim)
        ..rotate(-faceAngle)
        ..drawPath(
          _crescent(outer, 0.1),
          Paint()..color = DialInColors.metalDark,
        )
        ..restore();
    } else {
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
    }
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
    canvas.drawPath(rim, outline);
    if (!inked) canvas.drawCircle(Offset.zero, rimInner, outline);

    // Brushed metal face; C4: flat cream with a hard shade and a swash.
    final faceRect = Rect.fromCircle(center: Offset.zero, radius: faceR);
    if (inked) {
      canvas
        ..drawCircle(
          Offset.zero,
          rimInner,
          Paint()..color = DialInColors.dialFace,
        )
        ..save()
        ..rotate(-faceAngle)
        ..drawPath(
          _crescent(faceR, 0.09),
          Paint()..color = DialInColors.cupShade,
        )
        // On the metal rim, clear of the range arcs and the numbers;
        // slightly soft, a glint rather than a stroke.
        ..drawArc(
          Rect.fromCircle(
            center: Offset.zero,
            radius: (rimInner + outer * 0.965) / 2,
          ),
          math.pi * 1.12,
          math.pi * 0.26,
          false,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.8)
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = stroke * 1.6
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, stroke * 0.5),
        )
        ..restore();
    } else {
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
    }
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
      final a = i * 2 * math.pi / clicksPerTurn + _zero;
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
        final tp = _label(labelFor(i ~/ clicksPerLabel), labelSize, this.ink);
        final pos = dir * (faceR * 0.70);
        canvas
          ..save()
          ..translate(pos.dx, pos.dy)
          ..rotate(a - math.pi / 2);
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
        canvas.restore();
      }
    }

    _paintMarks(canvas, faceR, stroke);

    // Ghost marker for the suggestion: a ring around both mark bands.
    if (ghost != null) {
      final a = ghost! * 2 * math.pi / clicksPerTurn + _zero;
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

    if (inked) {
      canvas
        ..restore()
        ..drawPath(_inkCircle(rimInner, 2).shift(c), outline);
    } else {
      canvas
        ..drawCircle(Offset.zero, faceR, outline)
        ..restore();
    }

    // Glossy cap (does not rotate, so its highlight stays put). Pushed in,
    // it sinks into its shadow, shrinks a little and gets an inner shadow.
    final p = capPress;
    final capShadow = Offset(shadow * 0.6, shadow * 0.6);
    final capC = c + capShadow * p;
    final capR = faceR * 0.36 * (1 - 0.03 * p);
    final capRect = Rect.fromCircle(center: capC, radius: capR);
    if (inked) {
      _paintInkedCap(canvas, c + capShadow, capC, capR, faceR * 0.36, stroke);
      _paintFinerArrow(canvas, capC, capR, stroke);
    } else {
      canvas
        ..drawCircle(c + capShadow, faceR * 0.36, ink)
        ..drawCircle(
          capC,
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
            center: capC + Offset(-capR * 0.28, -capR * 0.42),
            width: capR * 0.9,
            height: capR * 0.42,
          ),
          Paint()
            ..color = Colors.white.withValues(
              alpha: (depth == SurfaceDepth.satin ? 0.45 : 0.7) * (1 - p * 0.6),
            ),
        );
      }
      if (p > 0) {
        canvas
          ..save()
          ..clipPath(Path()..addOval(capRect))
          ..drawCircle(
            capC + Offset(capR * 0.14, capR * 0.14),
            capR,
            Paint()
              ..color = this.ink.withValues(alpha: 0.28 * p)
              ..style = PaintingStyle.stroke
              ..strokeWidth = capR * 0.26,
          )
          ..restore();
      }
      canvas.drawCircle(capC, capR, outline);
      _paintFinerArrow(canvas, capC, capR, stroke);
    }

    // Fixed pointer at the bottom, pointing up into the face.
    final tipY = c.dy + faceR - faceR * 0.16;
    final baseY = c.dy + outer + shadow * 0.2;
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

  /// C4 cap: flat [capColor], one hard shade, a white swash, a wobbly line.
  void _paintInkedCap(
    Canvas canvas,
    Offset shadowAt,
    Offset at,
    double r,
    double restR,
    double stroke,
  ) {
    final p = capPress;
    final shape = _inkCircle(r, 3).shift(at);
    canvas
      ..drawPath(_inkCircle(restR, 4).shift(shadowAt), Paint()..color = ink)
      ..drawPath(shape, Paint()..color = capColor)
      ..save()
      ..clipPath(shape)
      ..drawPath(
        _crescent(r, 0.16).shift(at),
        Paint()..color = Color.lerp(capColor, DialInColors.orange, 0.3)!,
      )
      ..drawArc(
        Rect.fromCircle(center: at, radius: r * 0.7),
        math.pi * 1.12,
        math.pi * 0.26,
        false,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.8 * (1 - p * 0.6))
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = math.max(2.5, r * 0.07)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.025),
      );
    if (p > 0) {
      canvas.drawCircle(
        at + Offset(r * 0.14, r * 0.14),
        r,
        Paint()
          ..color = ink.withValues(alpha: 0.28 * p)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.26,
      );
    }
    canvas
      ..restore()
      ..drawPath(
        shape,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
  }

  /// The bottom-right sliver of a circle of radius [r] at the origin left
  /// over when the circle is shifted up-left by [share] of [r]: a hard shade.
  static Path _crescent(double r, double share) {
    final key = (r, share);
    return _crescents[key] ??= () {
      if (_crescents.length > 24) _crescents.clear();
      return Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r)),
        Path()..addOval(
          Rect.fromCircle(center: Offset(-r * share, -r * share), radius: r),
        ),
      );
    }();
  }

  static final _crescents = <(double, double), Path>{};

  /// A hand-inked circle of radius [r] at the origin, cached per size.
  static Path _inkCircle(double r, int seed) {
    final key = (r, seed);
    return _inkCircles[key] ??= () {
      if (_inkCircles.length > 24) _inkCircles.clear();
      return inkWobble(
        Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r)),
        amplitude: 0.45,
        seed: seed,
      );
    }();
  }

  static final _inkCircles = <(double, int), Path>{};

  /// A curved arrow along the cap's bottom, next to the pointer, showing
  /// the way the wheel turns to grind finer, with [finerLabel] above it.
  /// Both lean towards the arrowhead, so the label reads as "this way".
  void _paintFinerArrow(Canvas canvas, Offset c, double capR, double stroke) {
    final turn = finerTurn;
    if (turn == null) return;
    final cw = turn == TurnDirection.clockwise;
    // Clockwise ends lower left, counterclockwise lower right.
    final lean = cw ? 1.0 : -1.0;
    final r = capR * 0.62;
    const sweep = math.pi * 0.62;
    final start = math.pi / 2 - sweep / 2 + lean * math.pi * 0.07;
    final rect = Rect.fromCircle(center: c, radius: r);
    final arc = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke * 1.3
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, start, sweep, false, arc);
    final end = cw ? start + sweep : start;
    final tip = c + Offset(math.cos(end), math.sin(end)) * r;
    // Tangent at the tip, in the direction of travel.
    final t = Offset(-math.sin(end), math.cos(end)) * (cw ? 1 : -1);
    final n = Offset(math.cos(end), math.sin(end));
    final head = capR * 0.2;
    final tri = Path()
      ..moveTo(tip.dx + t.dx * head * 0.6, tip.dy + t.dy * head * 0.6)
      ..lineTo(
        tip.dx - t.dx * head * 0.5 + n.dx * head * 0.6,
        tip.dy - t.dy * head * 0.5 + n.dy * head * 0.6,
      )
      ..lineTo(
        tip.dx - t.dx * head * 0.5 - n.dx * head * 0.6,
        tip.dy - t.dy * head * 0.5 - n.dy * head * 0.6,
      )
      ..close();
    canvas
      ..drawPath(tri, Paint()..color = DialInColors.orange)
      ..drawPath(
        tri,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke * 0.8
          ..strokeJoin = StrokeJoin.round,
      );
    final label = finerLabel;
    if (label == null) return;
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: DialInFonts.display,
          fontWeight: FontWeight.w800,
          fontSize: math.max(10, capR * 0.24).toDouble(),
          color: ink,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: capR * 1.2);
    // The label sits over the arrow's tail, pushed out to the cap's edge
    // (less padding), so it never covers the arrowhead.
    final bottom = r * 0.5;
    final reach =
        math.sqrt(capR * capR - bottom * bottom) - capR * 0.14 - stroke;
    final dx = lean > 0 ? reach - tp.width : -reach;
    tp.paint(canvas, c + Offset(dx, bottom - tp.height));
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
      final values = [
        for (final m in inRing)
          if (!m.faded) m.value,
      ]..sort();
      // Dots on the same click scatter, whatever their ticks.
      final span = values.isEmpty ? 0 : values.last - values.first;
      if (span > 0 && span < clicksPerTurn) {
        // One colour, or light to dark from the fine end (espresso: the
        // roasts, as light roasts grind finer).
        final colors =
            {
              for (final m in inRing)
                if (!m.faded) m.color,
            }.toList()..sort(
              (a, b) => b.computeLuminance().compareTo(a.computeLuminance()),
            );
        final start = values.first * step + _zero;
        final sweep = span * step;
        final band = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = faceR * 0.085
          ..strokeCap = StrokeCap.round;
        if (colors.length == 1) {
          band.color = colors.single.withValues(alpha: 0.38);
        } else {
          // Turned back a little, so the round cap at the start keeps
          // the first colour.
          const cap = 0.3;
          band.shader = SweepGradient(
            startAngle: cap,
            endAngle: cap + sweep,
            colors: [for (final c in colors) c.withValues(alpha: 0.5)],
            transform: GradientRotation(start - cap),
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: r));
        }
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: r),
          start,
          sweep,
          false,
          band,
        );
      }
      final seen = <int, int>{};
      for (final m in inRing) {
        final key = m.value.round();
        final nth = seen[key] = (seen[key] ?? -1) + 1;
        final a = m.value * step + _zero;
        final p =
            Offset(math.cos(a), math.sin(a)) * (r + _scatter(nth) * faceR);
        final dot = faceR * 0.036;
        final alpha = m.faded ? 0.35 : 1.0;
        canvas
          ..drawCircle(
            p,
            dot,
            Paint()..color = m.color.withValues(alpha: alpha),
          )
          ..drawCircle(
            p,
            dot,
            Paint()
              ..color = ink.withValues(alpha: alpha)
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
      old.finerTurn != finerTurn ||
      old.finerLabel != finerLabel ||
      old.capPress != capPress ||
      old.ink != ink ||
      old.depth != depth ||
      old.radius != radius;
}
