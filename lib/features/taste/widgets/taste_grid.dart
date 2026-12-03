import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/features/taste/widgets/fix_badge.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// The taste colours (CLAUDE.md §15.3): sour lime, bitter green-grey.
/// Reserved for Taste & Fix.
Color tasteColor(Extraction e) => switch (e) {
  Extraction.sour => DialInColors.lime,
  Extraction.balanced => DialInColors.latte,
  Extraction.bitter => DialInColors.bitter,
};

/// The cheat sheet's 3×3 grid (CLAUDE.md §7): the extraction axis across,
/// the body (espresso) or strength (filter) axis down, and in each cell
/// what the cup tastes like, the one fix and its arrow. A legend under the
/// grid explains the arrows. Tapping a cell picks it; the picked cell is
/// yellow.
class TasteGrid extends StatelessWidget {
  const TasteGrid({
    required this.method,
    required this.selected,
    required this.onPick,
    super.key,
  });

  final BrewMethod method;
  final Taste? selected;
  final ValueChanged<Taste> onPick;

  static const _axisWidth = 16.0;
  static const _labelWidth = 50.0;
  static const _gap = 6.0;
  static const double _lead = _axisWidth + _labelWidth;

  static const _axisStyle = TextStyle(
    fontFamily: DialInFonts.body,
    fontWeight: FontWeight.w500,
    fontSize: 11,
    color: DialInColors.caramel,
  );
  static const _axisTitle = TextStyle(
    fontFamily: DialInFonts.display,
    fontWeight: FontWeight.w800,
    fontSize: 11.5,
    letterSpacing: 1.6,
    color: DialInColors.caramel,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: _lead + _gap / 2),
          child: _ExtractionAxis(
            under: l10n.tasteUnderExtracted,
            title: l10n.tasteAxisExtraction.toUpperCase(),
            over: l10n.tasteOverExtracted,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const SizedBox(width: _lead),
            for (final e in Extraction.values)
              Expanded(
                child: Center(
                  child: _ColumnHeader(
                    label: l10n.extractionName(e),
                    color: tasteColor(e),
                    onDark: e == Extraction.bitter,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: _axisWidth,
                child: _BodyAxis(
                  title:
                      (method == BrewMethod.espresso
                              ? l10n.tasteAxisBody
                              : l10n.tasteAxisStrength)
                          .toUpperCase(),
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    for (final s in Strength.values)
                      Padding(
                        padding: const EdgeInsets.only(top: _gap),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(
                                width: _labelWidth,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 4),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        l10n
                                            .strengthName(method, s)
                                            .toUpperCase(),
                                        maxLines: 1,
                                        style: const TextStyle(
                                          fontFamily: DialInFonts.display,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 11.5,
                                          letterSpacing: 0.8,
                                          color: DialInColors.caramel,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              for (final e in Extraction.values)
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: _gap / 2,
                                    ),
                                    child: _Cell(
                                      method: method,
                                      taste: CupTaste(e, s),
                                      selected: selected == CupTaste(e, s),
                                      onPick: onPick,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(left: _lead + _gap / 2, right: 3),
          child: _Legend(method: method),
        ),
      ],
    );
  }
}

/// `← under-extracted ——— EXTRACTION ——— over-extracted →`.
class _ExtractionAxis extends StatelessWidget {
  const _ExtractionAxis({
    required this.under,
    required this.title,
    required this.over,
  });

  final String under;
  final String title;
  final String over;

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    Widget label(Widget child) => ColoredBox(
      color: bg,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: child,
      ),
    );
    return ExcludeSemantics(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Center(
              child: Container(height: 1.5, color: DialInColors.caramel),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: label(
                    Row(
                      children: [
                        const Icon(
                          Icons.west_rounded,
                          size: 14,
                          color: DialInColors.caramel,
                        ),
                        const SizedBox(width: 3),
                        Text(under, style: TasteGrid._axisStyle),
                      ],
                    ),
                  ),
                ),
              ),
              label(Text(title, style: TasteGrid._axisTitle)),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: label(
                    Row(
                      children: [
                        Text(over, style: TasteGrid._axisStyle),
                        const SizedBox(width: 3),
                        const Icon(
                          Icons.east_rounded,
                          size: 14,
                          color: DialInColors.caramel,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// `▲ 💧 BODY CONCENTRATION ▼`, read bottom to top.
class _BodyAxis extends StatelessWidget {
  const _BodyAxis({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Column(
      children: [
        const SizedBox(height: 6),
        const Icon(
          Icons.arrow_drop_up_rounded,
          size: 18,
          color: DialInColors.caramel,
        ),
        Expanded(
          child: RotatedBox(
            quarterTurns: 3,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    const Icon(
                      Icons.water_drop_outlined,
                      size: 13,
                      color: DialInColors.caramel,
                    ),
                    const SizedBox(width: 6),
                    Text(title, maxLines: 1, style: TasteGrid._axisTitle),
                  ],
                ),
              ),
            ),
          ),
        ),
        const Icon(
          Icons.arrow_drop_down_rounded,
          size: 18,
          color: DialInColors.caramel,
        ),
      ],
    ),
  );
}

class _ColumnHeader extends StatelessWidget {
  const _ColumnHeader({
    required this.label,
    required this.color,
    required this.onDark,
  });

  final String label;
  final Color color;
  final bool onDark;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: -0.02,
    child: ChunkySurface(
      color: color,
      radius: double.infinity,
      shadowOffset: const Offset(2, 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label.toUpperCase(),
          maxLines: 1,
          style: TextStyle(
            fontFamily: DialInFonts.display,
            fontWeight: FontWeight.w800,
            fontSize: 12,
            letterSpacing: 1.2,
            color: onDark ? DialInColors.cream : DialInColors.ink,
          ),
        ),
      ),
    ),
  );
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.method,
    required this.taste,
    required this.selected,
    required this.onPick,
  });

  final BrewMethod method;
  final CupTaste taste;
  final bool selected;
  final ValueChanged<Taste> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final surface = Theme.of(context).colorScheme.surfaceContainerLowest;
    final sweet = taste.isSweetSpot;
    final tint = switch (taste.extraction) {
      _ when selected => DialInColors.yellow,
      _ when sweet => DialInColors.roast,
      Extraction.sour => Color.lerp(surface, DialInColors.lime, 0.28)!,
      Extraction.balanced => Color.lerp(surface, DialInColors.latte, 0.32)!,
      Extraction.bitter => Color.lerp(surface, DialInColors.bitter, 0.18)!,
    };
    final onDark = sweet && !selected;
    final ink = onDark ? DialInColors.cream : DialInColors.ink;
    final feel = l10n.tasteFeel(method, taste);
    final fix = TasteFix.of(method, taste);
    final amount = fixAmount(l10n, fix);
    final cell = Pressable(
      onPressed: () => onPick(taste),
      selected: selected,
      semanticLabel: l10n.tasteGridSemantics(
        l10n.tasteName(method, taste),
        feel,
      ),
      builder: (context, pressed) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 74),
        child: ChunkySurface(
          color: tint,
          radius: 12,
          shadowOffset: selected
              ? const Offset(1, 1)
              : sweet
              ? const Offset(4, 4)
              : const Offset(3, 3),
          pressed: pressed,
          padding: const EdgeInsets.fromLTRB(8, 7, 5, 8),
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        feel,
                        style: TextStyle(
                          fontFamily: DialInFonts.body,
                          fontWeight: FontWeight.w500,
                          fontSize: 11.5,
                          height: 1.2,
                          color: ink.withValues(alpha: 0.82),
                        ),
                      ),
                    ),
                    if (FixBadge.hasBadge(fix))
                      Padding(
                        padding: const EdgeInsets.only(left: 3),
                        child: FixBadge(fix: fix, size: 20),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text.rich(
                  TextSpan(
                    text: l10n.fixActionName(fix.action),
                    children: [
                      if (amount.isNotEmpty)
                        TextSpan(
                          text: ' $amount',
                          style: const TextStyle(
                            fontFamily: DialInFonts.body,
                            fontWeight: FontWeight.w500,
                            fontSize: 11,
                          ),
                        ),
                    ],
                  ),
                  style: TextStyle(
                    fontFamily: DialInFonts.display,
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    height: 1.1,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    // The sweet spot sits a little askew, like a sticker.
    return sweet ? Transform.rotate(angle: -0.025, child: cell) : cell;
  }
}

/// `(↗) Grind pulls extraction and body together  💧  (↓) Yield
/// fine-tunes body`.
class _Legend extends StatelessWidget {
  const _Legend({required this.method});

  final BrewMethod method;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final espresso = method == BrewMethod.espresso;
    const style = TextStyle(
      fontFamily: DialInFonts.body,
      fontWeight: FontWeight.w500,
      fontSize: 11,
      height: 1.2,
      color: DialInColors.ink,
    );
    const bold = TextStyle(
      fontFamily: DialInFonts.display,
      fontWeight: FontWeight.w800,
      fontSize: 12.5,
    );
    Widget half(IconData icon, Color color, String name, String what) => Row(
      children: [
        ArrowDisc(icon: icon, color: color, size: 18),
        const SizedBox(width: 6),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '$name ', style: bold),
                TextSpan(text: what),
              ],
            ),
            style: style,
          ),
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          colors: [
            Color.lerp(DialInColors.cream, DialInColors.yellow, 0.35)!,
            Color.lerp(DialInColors.cream, DialInColors.orange, 0.16)!,
          ],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: half(
              Icons.north_east_rounded,
              DialInColors.yellow,
              l10n.tasteLegendGrind,
              espresso
                  ? l10n.tasteLegendGrindEspresso
                  : l10n.tasteLegendGrindFilter,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Icon(
              Icons.water_drop_outlined,
              size: 16,
              color: DialInColors.caramel,
            ),
          ),
          Expanded(
            child: half(
              Icons.south_rounded,
              DialInColors.orange,
              espresso ? l10n.tasteLegendYield : l10n.tasteLegendRatio,
              espresso
                  ? l10n.tasteLegendYieldEspresso
                  : l10n.tasteLegendRatioFilter,
            ),
          ),
        ],
      ),
    );
  }
}
