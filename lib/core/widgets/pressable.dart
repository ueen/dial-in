import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Press behaviour shared by all chunky controls: a quick "squish" on press,
/// a springy release, keyboard activation and semantics. Silent: only
/// the grinder and the filter guide buzz.
///
/// [builder] receives the press amount (0 = up, 1 = fully pressed).
class Pressable extends StatefulWidget {
  const Pressable({
    required this.builder,
    required this.onPressed,
    this.semanticLabel,
    this.selected,
    this.isButton = true,
    super.key,
  });

  final Widget Function(BuildContext context, double pressed) builder;

  /// `null` disables the control.
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final bool? selected;
  final bool isButton;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 70),
    reverseDuration: const Duration(milliseconds: 260),
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _press,
    curve: Curves.easeOut,
    reverseCurve: Curves.elasticIn,
  );

  bool get _enabled => widget.onPressed != null;

  /// A pointer over it (web, desktop): it starts to sink.
  bool _hovered = false;

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  void _down() {
    if (!_enabled) return;
    unawaited(_press.forward());
  }

  void _up() => unawaited(_press.reverse());

  Future<void> _activate() async {
    if (!_enabled) return;
    await _press.forward();
    await _press.reverse();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: widget.isButton,
      enabled: _enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      onTap: _enabled ? widget.onPressed : null,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (on) => setState(() => _hovered = on),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _activate(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: (_) => _down(),
          onTapUp: (_) => _up(),
          onTapCancel: _up,
          onTap: widget.onPressed,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: _hovered && _enabled ? 0.25 : 0),
            duration: const Duration(milliseconds: 120),
            builder: (context, hover, _) => AnimatedBuilder(
              animation: _curve,
              builder: (context, _) {
                final t = math.max(_curve.value.clamp(0.0, 1.0), hover);
                return Transform.scale(
                  scale: 1 - 0.03 * t,
                  child: Opacity(
                    opacity: _enabled ? 1 : 0.5,
                    child: widget.builder(context, t),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
