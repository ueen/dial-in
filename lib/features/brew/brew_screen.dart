import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/widgets/pill_toggle.dart';
import 'package:dial_in/core/widgets/title_tabs.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/beans/widgets/bean_bar.dart';
import 'package:dial_in/features/brew/espresso_controller.dart';
import 'package:dial_in/features/brew/filter_body.dart';
import 'package:dial_in/features/brew/widgets/brew_actions.dart';
import 'package:dial_in/features/brew/widgets/brew_history.dart';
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
/// On top: the bean, then espresso / filter as tabs with the grind as a
/// bubble beside them (round 8). The last brews open from the app bar.
///
/// Espresso (§6.1, §16.5): In · Ratio · Out, presets (tap the picked one
/// again for a normale), the roast band's guide and a shot timer. Finish
/// saves the brew and marks the grind good; Fix taste hands the brew to
/// Taste & Fix.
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
    // Both notes stay loaded, so switching methods shows the note at once.
    for (final m in BrewMethod.values) {
      ref.watch(brewNoteProvider(beanId: bean?.id, method: m));
    }
    // The method as titles, the grind as a bubble at the end of the line.
    final tabs = Row(
      children: [
        Expanded(
          child: TitleTabs<BrewMethod>(
            options: [
              for (final m in BrewMethod.values)
                PillOption(m, l10n.methodName(m)),
            ],
            selected: method,
            onChanged: ref
                .read(workContextControllerProvider.notifier)
                .selectMethod,
          ),
        ),
        const SizedBox(width: 8),
        GrindBubble(bean: bean),
      ],
    );

    return WorkflowScaffold(
      workflow: Workflow.brew,
      // The bean bar scrolls away with the recipe.
      showBeanBar: false,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: BrewHistoryButton(beanId: bean?.id, method: method),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.only(bottom: 8),
        children: [
          const BeanBar(),
          const SizedBox(height: 12),
          tabs,
          const SizedBox(height: 12),
          if (method == BrewMethod.filter)
            FilterBody(bean: bean)
          else
            _EspressoBody(bean: bean),
          // Espresso shows its note above the timer; filter below the
          // recipe.
          if (method == BrewMethod.filter)
            BrewNoteCard(
              beanId: bean?.id,
              method: method,
              padding: const EdgeInsets.only(top: 14),
            ),
        ],
      ),
      bottom: method == BrewMethod.filter
          ? FilterBrewButton(bean: bean)
          : BrewActions(bean: bean, method: method),
    );
  }
}

/// The presets that leave a normale: one line, deselectable.
const List<EspressoPreset> _presets = [
  EspressoPreset.ristretto,
  EspressoPreset.lungo,
  EspressoPreset.turbo,
];

/// The custom chip's value in the preset row.
const Object _custom = #custom;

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
    // The bean's own recipe; none when it is just the roast's default.
    final plan = ref.watch(espressoPlanProvider(beanId: bean?.id)).value;
    final custom = plan == null || plan.recipe == defaults.recipe
        ? null
        : plan.recipe;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RecipeEditor(
          draft: draft,
          onDose: controller.setDose,
          onRatio: controller.setRatio,
          onYield: controller.setYield,
          onLink: controller.link,
        ),
        // Below the recipe, so In · Ratio · Out never move when it shows.
        GrindGuess(bean: bean, recipe: draft.recipe),
        const SizedBox(height: 14),
        // Normale is the roast's own ratio: tapping the picked preset
        // again goes back to it. The custom chip holds the bean's own
        // recipe (the last custom one, or Taste & Fix's); tapping it again
        // goes back to the roast's default.
        PillToggle<Object?>(
          options: [
            for (final p in _presets) PillOption(p, l10n.presetName(p)),
            if (custom != null)
              PillOption(
                _custom,
                l10n.brewCustomRecipe,
                icon: Icons.tune_rounded,
              ),
          ],
          selected: custom != null && draft.recipe == custom ? _custom : preset,
          alignment: WrapAlignment.center,
          onChanged: (p) {
            if (p == _custom) {
              if (draft.recipe == custom) {
                controller.load(defaults.recipe);
              } else {
                controller.load(custom!);
              }
            } else if (p is EspressoPreset) {
              if (p == preset && draft.recipe != custom) {
                controller.setRatio(defaults.ratioX10);
              } else {
                controller.preset(p);
              }
            }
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
        BrewNoteCard(
          beanId: bean?.id,
          method: BrewMethod.espresso,
          padding: const EdgeInsets.only(top: 14),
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
