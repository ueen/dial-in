import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:flutter/material.dart';

/// A tappable bar that shows the current choice (bean, grinder, brew), as
/// on the design board: the symbol in a sand well, the name big, an
/// optional detail line (with a colour dot, e.g. the roast) and a chevron
/// that hints at a picker. [label] is only read out. [trailing] replaces
/// the chevron; [dense] bars (half the width) leave it out.
class SelectorBar extends StatelessWidget {
  const SelectorBar({
    required this.leading,
    required this.label,
    required this.title,
    required this.onPressed,
    this.detail,
    this.detailDot,
    this.trailing,
    this.color,
    this.dense = false,
    super.key,
  });

  final Widget leading;
  final String label;
  final String title;
  final String? detail;

  /// A small inked dot before [detail], e.g. the roast colour.
  final Color? detailDot;
  final VoidCallback? onPressed;

  /// Replaces the chevron, e.g. with a clear button.
  final Widget? trailing;
  final Color? color;
  final bool dense;

  /// The well around the symbol.
  static const well = 52.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final detail = this.detail;
    final dot = detailDot;
    final trailing =
        this.trailing ??
        (dense
            ? null
            : const Padding(
                padding: EdgeInsets.only(right: 8),
                child: ExcludeSemantics(
                  child: Icon(
                    Icons.expand_more_rounded,
                    color: DialInColors.ink,
                    size: 28,
                  ),
                ),
              ));
    return Pressable(
      semanticLabel: ['$label: $title', ?detail].join(', '),
      onPressed: onPressed,
      builder: (context, pressed) => ChunkySurface(
        color: color ?? DialInColors.paper,
        radius: 14,
        shadowOffset: const Offset(4, 4),
        pressed: pressed,
        // Right next to the symbol's well: a small one.
        swash: 0.6,
        padding: EdgeInsets.fromLTRB(9, 9, trailing == null ? 10 : 4, 9),
        child: Row(
          children: [
            ExcludeSemantics(
              child: SizedBox.square(
                dimension: well,
                child: ChunkySurface(
                  color: DialInColors.sand,
                  radius: 12,
                  shadowOffset: Offset.zero,
                  depth: SurfaceDepth.flat,
                  // The symbol has its own glint.
                  swash: 0,
                  child: SizedBox.square(
                    dimension: well,
                    child: Center(child: leading),
                  ),
                ),
              ),
            ),
            SizedBox(width: dense ? 10 : 12),
            Expanded(
              child: ExcludeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: text.titleLarge?.copyWith(
                        fontSize: dense ? 18 : 21,
                        height: 1.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (detail != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (dot != null) ...[
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: dot,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: DialInColors.ink,
                                  width: 2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 7),
                          ],
                          Expanded(
                            child: Text(
                              detail,
                              style: text.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: DialInColors.caramel,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            ?trailing,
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
            ?trailing,
          ],
        ),
      ),
    );
  }
}
