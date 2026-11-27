import 'dart:async';

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A chunky − value + stepper for small integers. Holding a button repeats,
/// faster the longer it is held.
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.format,
    this.semanticLabel,
    super.key,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int>? onChanged;
  final String Function(int value)? format;
  final String? semanticLabel;

  void _by(int delta) {
    final next = (value + delta).clamp(min, max);
    if (next != value) {
      unawaited(HapticFeedback.selectionClick());
      onChanged?.call(next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = (format ?? (v) => '$v')(value);
    return Semantics(
      label: semanticLabel,
      value: text,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StepButton(
            icon: Icons.remove,
            label: l10n.stepperLess,
            onStep: onChanged == null || value <= min ? null : () => _by(-1),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 52),
            child: ExcludeSemantics(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: DialInFonts.display,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  color: DialInColors.ink,
                ),
              ),
            ),
          ),
          StepButton(
            icon: Icons.add,
            label: l10n.stepperMore,
            onStep: onChanged == null || value >= max ? null : () => _by(1),
          ),
        ],
      ),
    );
  }
}

/// Round chunky button that fires [onStep] on tap and repeatedly while held.
class StepButton extends StatefulWidget {
  const StepButton({
    required this.icon,
    required this.label,
    required this.onStep,
    this.size = 44,
    this.color,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onStep;
  final double size;
  final Color? color;

  @override
  State<StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<StepButton> {
  Timer? _repeat;
  int _ticks = 0;

  void _start() {
    _ticks = 0;
    _repeat = Timer(const Duration(milliseconds: 400), _tick);
  }

  void _tick() {
    if (!mounted || widget.onStep == null) return _stop();
    widget.onStep!();
    _ticks++;
    final ms = _ticks < 5 ? 160 : (_ticks < 15 ? 90 : 45);
    _repeat = Timer(Duration(milliseconds: ms), _tick);
  }

  void _stop() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onStep != null;
    return GestureDetector(
      onLongPressStart: enabled ? (_) => _start() : null,
      onLongPressEnd: (_) => _stop(),
      onLongPressCancel: _stop,
      child: Pressable(
        onPressed: widget.onStep,
        semanticLabel: widget.label,
        builder: (context, pressed) => SizedBox.square(
          dimension: widget.size,
          child: ChunkySurface(
            color:
                widget.color ??
                Theme.of(context).colorScheme.surfaceContainerLowest,
            radius: double.infinity,
            shadowOffset: const Offset(2, 2),
            pressed: pressed,
            child: Center(
              child: Icon(
                widget.icon,
                size: widget.size * 0.5,
                color: enabled
                    ? DialInColors.ink
                    : DialInColors.ink.withValues(alpha: 0.3),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
