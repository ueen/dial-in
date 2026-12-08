import 'dart:async';

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/number_stepper.dart';
import 'package:dial_in/domain/brew/espresso_draft.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  static const gramStep = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = draft.recipe;
    final link = draft.link;
    return ChunkyCard(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Value(
                  label: l10n.brewIn,
                  text: l10n.brewGrams(l10n.tenths(r.doseDg)),
                  value: r.doseDg,
                  computed: link == ChainLink.ratioOut,
                  step: gramStep,
                  onChanged: onDose,
                ),
              ),
              _LinkButton(
                active: link == ChainLink.inRatio,
                label: l10n.brewLinkInRatio,
                onPressed: () => onLink(ChainLink.inRatio),
              ),
              Expanded(
                child: _Value(
                  label: l10n.brewRatio,
                  text: l10n.brewRatioValue(l10n.tenths(r.ratioX10)),
                  value: r.ratioX10,
                  onChanged: onRatio,
                ),
              ),
              _LinkButton(
                active: link == ChainLink.ratioOut,
                label: l10n.brewLinkRatioOut,
                onPressed: () => onLink(ChainLink.ratioOut),
              ),
              Expanded(
                child: _Value(
                  label: l10n.brewOut,
                  text: l10n.brewGrams(l10n.tenths(r.yieldDg)),
                  value: r.yieldDg,
                  computed: link == ChainLink.inRatio,
                  step: gramStep,
                  onChanged: onYield,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            link == ChainLink.inRatio ? l10n.brewKeepDose : l10n.brewKeepYield,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// One of In, Ratio, Out: label, the value (tap to type) and − / +.
/// Values are in tenths; the steppers move by [step] tenths, onto the
/// next multiple of it (16.3 → 16.5, not 16.8).
class _Value extends StatelessWidget {
  const _Value({
    required this.label,
    required this.text,
    required this.value,
    required this.onChanged,
    this.computed = false,
    this.step = 1,
  });

  final String label;
  final String text;
  final int value;

  /// Outside the active link: it follows the other two, drawn in brown.
  final bool computed;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(label, style: theme.labelLarge),
        const SizedBox(height: 2),
        Semantics(
          button: true,
          label: l10n.brewEnterValue(label),
          value: text,
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => unawaited(_type(context)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  text,
                  style: theme.headlineMedium?.copyWith(
                    color: computed ? DialInColors.roast : null,
                  ),
                  maxLines: 1,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            StepButton(
              icon: Icons.remove_rounded,
              label: '$label −',
              size: 36,
              onStep: () => onChanged(_snap(value - 1, down: true)),
            ),
            const SizedBox(width: 6),
            StepButton(
              icon: Icons.add_rounded,
              label: '$label +',
              size: 36,
              onStep: () => onChanged(_snap(value + 1, down: false)),
            ),
          ],
        ),
      ],
    );
  }

  /// The next multiple of [step] at or beyond [v] in the step's direction.
  int _snap(int v, {required bool down}) {
    final r = v % step;
    if (r == 0) return v;
    return down ? v - r : v + step - r;
  }

  Future<void> _type(BuildContext context) async {
    final l10n = context.l10n;
    final controller = TextEditingController(text: l10n.tenths(value));
    final result = await showDialog<int>(
      context: context,
      builder: (context) {
        void submit() {
          final v = double.tryParse(
            controller.text.trim().replaceAll(',', '.'),
          );
          Navigator.of(context).pop(v == null ? null : (v * 10).round());
        }

        return AlertDialog(
          title: Text(l10n.brewEnterValue(label)),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
            ],
            onSubmitted: (_) => submit(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.actionCancel),
            ),
            ChunkyButton(label: l10n.actionSave, onPressed: submit),
          ],
        );
      },
    );
    controller.dispose();
    if (result != null) onChanged(result);
  }
}

/// A chain link between two values: closed and yellow when active.
class _LinkButton extends StatelessWidget {
  const _LinkButton({
    required this.active,
    required this.label,
    required this.onPressed,
  });

  final bool active;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 34),
      child: Semantics(
        toggled: active,
        child: Tooltip(
          message: active ? '$label · ${l10n.brewLinked}' : label,
          child: InkResponse(
            onTap: active ? null : onPressed,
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
