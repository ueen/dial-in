import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:flutter/material.dart';

/// A tappable bar that shows the current choice (bean, grinder, brew):
/// a small picture, a label, the name and an optional detail line. The
/// [trailing] widget defaults to an "unfold" icon that hints at a picker.
class SelectorBar extends StatelessWidget {
  const SelectorBar({
    required this.leading,
    required this.label,
    required this.title,
    required this.onPressed,
    this.detail,
    this.trailing,
    this.color,
    super.key,
  });

  final Widget leading;
  final String label;
  final String title;
  final String? detail;
  final VoidCallback? onPressed;

  /// Replaces the unfold icon, e.g. with a clear button.
  final Widget? trailing;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final detail = this.detail;
    return Pressable(
      semanticLabel: ['$label: $title', ?detail].join(', '),
      onPressed: onPressed,
      builder: (context, pressed) => ChunkySurface(
        color: color ?? Theme.of(context).colorScheme.surfaceContainerLowest,
        radius: 14,
        shadowOffset: const Offset(3, 3),
        pressed: pressed,
        padding: EdgeInsets.fromLTRB(10, 8, trailing == null ? 12 : 4, 8),
        child: Row(
          children: [
            ExcludeSemantics(child: leading),
            const SizedBox(width: 10),
            Expanded(
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: text.labelSmall),
                    Text(
                      title,
                      style: text.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (detail != null)
                      Text(
                        detail,
                        style: text.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ),
            trailing ??
                const ExcludeSemantics(
                  child: Icon(
                    Icons.unfold_more_rounded,
                    color: DialInColors.ink,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

/// One choice in a picker sheet. Selected rows are yellow with a check;
/// [trailing] (e.g. a settings button) sits at the end.
class PickerRow extends StatelessWidget {
  const PickerRow({
    required this.leading,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.selected = false,
    this.color,
    this.trailing,
    super.key,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final subtitle = this.subtitle;
    final trailing = this.trailing;
    return Pressable(
      onPressed: onTap,
      selected: selected,
      semanticLabel: title,
      builder: (context, pressed) => ChunkySurface(
        color: selected
            ? DialInColors.yellow
            : color ?? Theme.of(context).colorScheme.surfaceContainerLowest,
        radius: 14,
        shadowOffset: selected ? const Offset(1, 1) : const Offset(3, 3),
        pressed: pressed,
        padding: EdgeInsets.fromLTRB(12, 10, trailing == null ? 12 : 4, 10),
        child: Row(
          children: [
            ExcludeSemantics(
              child: SizedBox(width: 36, child: Center(child: leading)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: DialInFonts.display,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                        color: DialInColors.ink,
                      ),
                    ),
                    if (subtitle != null) Text(subtitle, style: text.bodySmall),
                  ],
                ),
              ),
            ),
            if (selected)
              const ExcludeSemantics(child: Icon(Icons.check_rounded)),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
