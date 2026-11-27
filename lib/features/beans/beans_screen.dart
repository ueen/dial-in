import 'dart:async';

import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/beans/widgets/bean_bar.dart';
import 'package:dial_in/features/beans/widgets/new_bean_dialog.dart';
import 'package:dial_in/features/workflow/workflow_scaffold.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Phase 2 stand-in for the Beans workflow: a list and "+ New bean", so
/// Grind always has a bean to work with. Photo + crop arrive in phase 3.
///
/// The whole screen is the bean selector (CLAUDE.md §13): tapping a bean
/// picks it and moves on to Brew, or back to Grind when Grind sent us here.
class BeansScreen extends ConsumerWidget {
  const BeansScreen({this.needForGrind = false, super.key});

  /// Opened by Grind because there was no bean: show why, and go back to
  /// Grind once a bean exists.
  final bool needForGrind;

  void _pick(BuildContext context, WidgetRef ref, Bean bean) {
    ref.read(workContextControllerProvider.notifier).selectBean(bean.id);
    context.go(
      Routes.workflow(needForGrind ? Workflow.grind : Workflow.brew),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final bean = await showNewBeanDialog(context, ref);
    if (bean == null || !context.mounted) return;
    _pick(context, ref, bean);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final beans = ref.watch(beansProvider).value ?? const <Bean>[];
    final selected = ref.watch(selectedBeanProvider);
    return WorkflowScaffold(
      workflow: Workflow.beans,
      showBeanBar: false,
      body: ListView(
        children: [
          if (needForGrind) ...[
            ChunkyCard(
              color: DialInColors.yellow,
              padding: const EdgeInsets.all(14),
              child: Text(l10n.beansNeededForGrind, style: text.titleSmall),
            ),
            const SizedBox(height: 12),
          ],
          Text(l10n.beansCount(beans.length), style: text.titleMedium),
          if (beans.isNotEmpty) Text(l10n.beansTapHint, style: text.bodySmall),
          const SizedBox(height: 8),
          for (final b in beans) ...[
            ChunkyCard(
              color: b.id == selected?.id ? DialInColors.lime : null,
              semanticLabel: l10n.beanName(b),
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              onTap: () => _pick(context, ref, b),
              child: Row(
                children: [
                  BeanSwatch(bean: b),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.beanName(b), style: text.titleMedium),
                        Text(
                          l10n.roastName(b.roastLevel),
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (b.id == selected?.id)
                    const Icon(Icons.check_rounded)
                  else
                    const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),
          ChunkyButton(
            label: l10n.beanNew,
            leading: const Icon(Icons.add_rounded),
            expand: true,
            onPressed: () => unawaited(_add(context, ref)),
          ),
        ],
      ),
    );
  }
}
