import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/pill_toggle.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:flutter/material.dart';

/// Tabs that read as titles: a tray with one segment per option, the
/// selected one raised in yellow, the others faded. For choices that
/// switch the whole screen below (espresso / filter), where [PillToggle]
/// would read as just another setting.
class ChunkyTabs<T> extends StatelessWidget {
  const ChunkyTabs({
    required this.options,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<PillOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => ChunkySurface(
    color: Theme.of(context).colorScheme.surfaceContainerLowest,
    radius: 16,
    shadowOffset: const Offset(3, 3),
    padding: const EdgeInsets.all(4),
    child: Row(
      children: [
        for (final o in options)
          Expanded(
            child: _Tab(
              label: o.label,
              selected: o.value == selected,
              onPressed: () => onChanged(o.value),
            ),
          ),
      ],
    ),
  );
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final title = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: DialInFonts.display,
        fontWeight: FontWeight.w800,
        fontSize: 20,
        height: 1.1,
        color: selected
            ? DialInColors.ink
            : DialInColors.ink.withValues(alpha: 0.45),
      ),
    );
    return Pressable(
      onPressed: selected ? () {} : onPressed,
      selected: selected,
      semanticLabel: label,
      builder: (context, pressed) => selected
          ? ChunkySurface(
              color: DialInColors.yellow,
              radius: 12,
              shadowOffset: const Offset(2, 2),
              pressed: pressed,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
              child: ExcludeSemantics(child: title),
            )
          : Padding(
              // Same box as the raised tab, so nothing jumps on a switch.
              padding: const EdgeInsets.fromLTRB(8, 9, 10, 11),
              child: ExcludeSemantics(child: title),
            ),
    );
  }
}
