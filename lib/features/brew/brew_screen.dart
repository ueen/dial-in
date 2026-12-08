import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/widgets/pill_toggle.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/brew/espresso_controller.dart';
import 'package:dial_in/features/brew/filter_body.dart';
import 'package:dial_in/features/brew/widgets/brew_actions.dart';
import 'package:dial_in/features/brew/widgets/grind_row.dart';
import 'package:dial_in/features/brew/widgets/recipe_editor.dart';
import 'package:dial_in/features/brew/widgets/shot_timer_card.dart';
import 'package:dial_in/features/workflow/brew_note.dart';
import 'package:dial_in/features/workflow/workflow_scaffold.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Workflow 3 (CLAUDE.md §6). Espresso or filter is picked here, and drives
/// what Grind saves and what Taste & Fix suggests.
///
/// Espresso (§6.1, §16.5): the grind on top, In · Ratio · Out, presets,
/// the roast band's guide and a shot timer. Finish saves the brew and marks
/// the grind good; Fix taste hands the brew to Taste & Fix.
///
/// Filter (§6.2): the recipe from the library and coffee/water
/// ([FilterBody]); Brew opens the step-by-step guide full screen, which
/// ends the same two ways.
class BrewScreen extends ConsumerWidget {
  const BrewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final method = ref.watch(workContextControllerProvider).method;
    final bean = ref.watch(selectedBeanProvider);
    final toggle = PillToggle<BrewMethod>(
      options: [
        for (final m in BrewMethod.values) PillOption(m, l10n.methodName(m)),
      ],
      selected: method,
      alignment: WrapAlignment.center,
      onChanged: ref.read(workContextControllerProvider.notifier).selectMethod,
    );

    return WorkflowScaffold(
      workflow: Workflow.brew,
      header: BeanGrindHeader(bean: bean),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 8),
        children: [
          toggle,
          BrewNoteCard(
            beanId: bean?.id,
            method: method,
            padding: const EdgeInsets.only(top: 12),
          ),
          const SizedBox(height: 12),
          if (method == BrewMethod.filter)
            FilterBody(bean: bean)
          else
            _EspressoBody(bean: bean),
        ],
      ),
      bottom: method == BrewMethod.filter
          ? FilterBrewButton(bean: bean)
          : BrewActions(bean: bean, method: method),
    );
  }
}

class _EspressoBody extends ConsumerWidget {
  const _EspressoBody({required this.bean});

  final Bean? bean;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final provider = espressoControllerProvider(bean?.id);
    final draft = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final preset = draft.preset;
    final defaults = RoastDefaults.of(bean?.roastLevel.band);
    final seconds = preset?.seconds ?? RoastDefaults.seconds;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GrindGuess(bean: bean, recipe: draft.recipe),
        RecipeEditor(
          draft: draft,
          onDose: controller.setDose,
          onRatio: controller.setRatio,
          onYield: controller.setYield,
          onLink: controller.link,
        ),
        const SizedBox(height: 14),
        PillToggle<EspressoPreset?>(
          options: [
            for (final p in EspressoPreset.values)
              PillOption(p, l10n.presetName(p)),
          ],
          selected: preset,
          onChanged: (p) {
            if (p != null) controller.preset(p);
          },
        ),
        const SizedBox(height: 10),
        Text(
          l10n.brewGuide(l10n.range(defaults.tempC), l10n.range(seconds)),
          style: text.titleSmall,
          textAlign: TextAlign.center,
        ),
        if (preset?.coarser ?? false)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.brewTurboHint,
              style: text.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 14),
        ShotTimerCard(
          timer: draft.timer,
          target: seconds,
          now: ref.watch(clockProvider),
          onStart: controller.startTimer,
          onStop: controller.stopTimer,
          onReset: controller.resetTimer,
          onTyped: controller.typeTime,
        ),
      ],
    );
  }
}
