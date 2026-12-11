import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:flutter/material.dart';

/// A round chunky button with one icon, for secondary actions next to a
/// line of text or in the app bar (history, set, …). Unlike `StepButton`
/// it does not repeat on long press.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = 44,
    this.color,
    this.shadowOffset = const Offset(2, 2),
    this.symbol,
    super.key,
  });

  final IconData icon;

  /// A drawn symbol in place of [icon], e.g. Home's settings gear.
  final Widget? symbol;
  final Offset shadowOffset;

  /// The tooltip and the semantic label.
  final String label;
  final VoidCallback? onPressed;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: label,
      child: Pressable(
        onPressed: onPressed,
        semanticLabel: label,
        builder: (context, pressed) => SizedBox.square(
          dimension: size,
          child: ChunkySurface(
            color:
                color ?? Theme.of(context).colorScheme.surfaceContainerLowest,
            radius: double.infinity,
            shadowOffset: shadowOffset,
            pressed: pressed,
            child: Center(
              child:
                  symbol ??
                  Icon(
                    icon,
                    size: size * 0.5,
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
