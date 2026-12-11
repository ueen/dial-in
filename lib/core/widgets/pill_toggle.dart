import 'dart:math' as math;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:flutter/material.dart';

class PillOption<T> {
  const PillOption(this.value, this.label, {this.icon});
  final T value;

  /// Shown, or read out when there is an [icon].
  final String label;

  /// A symbol instead of the label.
  final IconData? icon;
}

/// A row of slightly rotated pills, one of which is selected (like the
/// stickers on the cheat sheet). Wraps onto more lines when space is short.
class PillToggle<T> extends StatelessWidget {
  const PillToggle({
    required this.options,
    required this.selected,
    required this.onChanged,
    this.selectedColor = DialInColors.yellow,
    this.alignment = WrapAlignment.start,
    this.dashed = false,
    super.key,
  });

  final List<PillOption<T>> options;
  final T selected;
  final ValueChanged<T>? onChanged;
  final Color selectedColor;
  final WrapAlignment alignment;

  /// Dashed outlines, for a choice that stands apart (channeling).
  final bool dashed;

  /// Small alternating tilts, in degrees.
  static const _tilts = [-2.5, 1.5, -1.0, 2.0];

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surfaceContainerLowest;
    return Wrap(
      alignment: alignment,
      spacing: 6,
      runSpacing: 10,
      children: [
        for (final (i, o) in options.indexed)
          Transform.rotate(
            angle: _tilts[i % _tilts.length] * math.pi / 180,
            child: Pressable(
              onPressed: onChanged == null ? null : () => onChanged!(o.value),
              selected: o.value == selected,
              semanticLabel: o.label,
              builder: (context, pressed) {
                final isSelected = o.value == selected;
                return ChunkySurface(
                  color: isSelected ? selectedColor : surface,
                  radius: double.infinity,
                  shadowOffset: isSelected
                      ? const Offset(1, 1)
                      : const Offset(3, 3),
                  pressed: pressed,
                  dashed: dashed,
                  padding: o.icon == null
                      ? const EdgeInsets.symmetric(horizontal: 16, vertical: 9)
                      : const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                  child: ExcludeSemantics(
                    child: o.icon != null
                        ? Icon(o.icon, size: 22, color: DialInColors.ink)
                        : Text(
                            o.label,
                            style: const TextStyle(
                              fontFamily: DialInFonts.display,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: DialInColors.ink,
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
