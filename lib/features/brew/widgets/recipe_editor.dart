import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/spin_value.dart';
import 'package:dial_in/domain/brew/espresso_draft.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// In · Ratio · Out with the chain links between them (CLAUDE.md §6.1,
/// §11.2). Exactly one link is active; the value outside it is calculated.
class RecipeEditor extends StatelessWidget {
  const RecipeEditor({
    required this.draft,
    required this.onDose,
    required this.onRatio,
    required this.onYield,
    required this.onLink,
    super.key,
  });

  final EspressoDraft draft;
  final ValueChanged<int> onDose;
  final ValueChanged<int> onRatio;
  final ValueChanged<int> onYield;
  final ValueChanged<ChainLink> onLink;

  /// In and Out step by half a gram (in tenths); typing allows 0.1 g.
  /// The ratio steps by 0.1.
  static const gramStep = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = draft.recipe;
    final link = draft.link;
    return ChunkyCard(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: RecipeValue(
              label: l10n.brewInGrams,
              format: l10n.tenths,
              value: r.doseDg,
              computed: link == ChainLink.ratioOut,
              step: gramStep,
              onChanged: onDose,
            ),
          ),
          ChainLinkButton(
            active: link == ChainLink.inRatio,
            label: l10n.brewLinkInRatio,
            onPressed: link == ChainLink.inRatio
                ? null
                : () => onLink(ChainLink.inRatio),
          ),
          Expanded(
            child: RecipeValue(
              label: l10n.brewRatio,
              format: (v) => l10n.brewRatioValue(l10n.tenths(v)),
              editText: l10n.tenths,
              value: r.ratioX10,
              onChanged: onRatio,
            ),
          ),
          ChainLinkButton(
            active: link == ChainLink.ratioOut,
            label: l10n.brewLinkRatioOut,
            onPressed: link == ChainLink.ratioOut
                ? null
                : () => onLink(ChainLink.ratioOut),
          ),
          Expanded(
            child: RecipeValue(
              label: l10n.brewOutGrams,
              format: l10n.tenths,
              value: r.yieldDg,
              computed: link == ChainLink.inRatio,
              step: gramStep,
              onChanged: onYield,
            ),
          ),
        ],
      ),
    );
  }
}

/// A labelled value over a [SpinValue], in tenths by default: In, Ratio,
/// Out, or a filter recipe's coffee and water.
class RecipeValue extends StatelessWidget {
  const RecipeValue({
    required this.label,
    required this.format,
    required this.value,
    required this.onChanged,
    this.editText,
    this.computed = false,
    this.step = 1,
    this.min = 1,
    this.max = 9999,
    this.parse = tenthsFrom,
    super.key,
  });

  final String label;
  final String Function(int value) format;
  final String Function(int value)? editText;
  final int value;

  /// Outside the active link: it follows the other two, drawn in brown.
  final bool computed;
  final int step;
  final int min;
  final int max;
  final int? Function(String text) parse;
  final ValueChanged<int> onChanged;

  /// `16.5`, `16,5` or `1:2.5` → tenths.
  static int? tenthsFrom(String text) {
    final number = (text.contains(':') ? text.split(':').last : text)
        .replaceAll(',', '.');
    final v = double.tryParse(number);
    return v == null || v <= 0 ? null : (v * 10).round();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(label, style: text.labelLarge, maxLines: 1),
        const SizedBox(height: 2),
        SpinValue(
          value: value,
          format: format,
          editText: editText,
          parse: parse,
          onChanged: onChanged,
          label: label,
          step: step,
          min: min,
          max: max,
          color: computed ? DialInColors.roast : null,
        ),
      ],
    );
  }
}

/// A chain link between two values: closed and yellow when active.
/// Without [onPressed] it shows its state only.
class ChainLinkButton extends StatelessWidget {
  const ChainLinkButton({
    required this.active,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final bool active;
  final String label;

  /// `null` = can't be tapped (e.g. the active one of two links).
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Level with the numbers, below the labels.
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Semantics(
        toggled: active,
        child: Tooltip(
          message: active ? '$label · ${l10n.brewLinked}' : label,
          child: InkResponse(
            onTap: onPressed,
            radius: 22,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? DialInColors.yellow : Colors.transparent,
                border: Border.all(
                  color: active
                      ? DialInColors.ink
                      : DialInColors.ink.withValues(alpha: 0.35),
                  width: 2,
                ),
              ),
              child: Icon(
                active ? Icons.link_rounded : Icons.link_off_rounded,
                size: 18,
                color: active
                    ? DialInColors.ink
                    : DialInColors.ink.withValues(alpha: 0.5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
