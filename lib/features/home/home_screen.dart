import 'dart:async';

import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/core/widgets/round_icon_button.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/beans/widgets/bean_bar.dart';
import 'package:dial_in/features/settings/settings_sheet.dart';
import 'package:dial_in/features/workflow/workflow_style.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.appTitle, style: text.displaySmall),
                            const SizedBox(height: 2),
                            Text(l10n.homeTagline, style: text.bodyMedium),
                          ],
                        ),
                      ),
                      RoundIconButton(
                        icon: Icons.settings_rounded,
                        label: l10n.settingsTitle,
                        onPressed: () => unawaited(showSettings(context)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const SessionBar(),
                  const SizedBox(height: 16),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, c) {
                        const gap = 14.0;
                        final w = (c.maxWidth - gap) / 2;
                        final h = (c.maxHeight - gap) / 2;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (final wf in Workflow.values)
                              SizedBox(
                                width: w,
                                height: h,
                                child: WorkflowTile(workflow: wf),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The bean selector, with the roast level under the bean. Grinder and
/// method stay in their workflows (round 10): next to the bean they read
/// as if they were part of it.
class SessionBar extends ConsumerWidget {
  const SessionBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bean = ref.watch(selectedBeanProvider);
    // Always a detail line, so the bar keeps its height with or without
    // a bean.
    return BeanBar(
      detail: bean == null
          ? context.l10n.homeBeanPick
          : context.l10n.roastName(bean.roastLevel),
    );
  }
}

class WorkflowTile extends StatelessWidget {
  const WorkflowTile({required this.workflow, super.key});

  final Workflow workflow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final title = l10n.workflowTitle(workflow);
    return ChunkyCard(
      color: workflow.color,
      semanticLabel: title,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      onTap: () => context.go(Routes.workflow(workflow)),
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, c) {
            final iconSize = (c.maxHeight * 0.42).clamp(32.0, 96.0);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Center(
                    child: ComicIcon(workflow.icon, size: iconSize),
                  ),
                ),
                // Long titles ("Schmecken & Fixen") shrink to fit
                // instead of being cut off.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(title, style: text.titleLarge, maxLines: 1),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.workflowHint(workflow),
                  style: text.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
