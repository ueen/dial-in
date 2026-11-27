import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/beans/widgets/bean_bar.dart';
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
                      const SizedBox(width: 12),
                      _RoundIconButton(
                        label: l10n.homeStyles,
                        onPressed: () => context.go(Routes.styles),
                        child: const Icon(Icons.palette_outlined, size: 26),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const SessionCard(),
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

/// The current "dialing in" context: bean · grinder setting · method.
class SessionCard extends ConsumerWidget {
  const SessionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final bean = ref.watch(selectedBeanProvider);
    final grinder = ref.watch(selectedGrinderProvider);
    final method = ref.watch(workContextControllerProvider).method;
    final hasSession = bean != null || grinder != null;
    final detail = [
      if (grinder != null)
        '${grinder.name} ${l10n.grind(grinder.scale, grinder.position)}',
      l10n.methodName(method),
    ].join(' · ');
    return ChunkyCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        children: [
          if (bean != null)
            BeanSwatch(bean: bean, size: 36)
          else
            const ComicIcon(ComicIconKind.bean, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasSession
                      ? (bean == null ? l10n.beanNone : l10n.beanName(bean))
                      : l10n.homeNoSession,
                  style: text.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  hasSession ? detail : l10n.homeNoSessionHint,
                  style: text.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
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
                _NumberBadge(workflow.number),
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

class _NumberBadge extends StatelessWidget {
  const _NumberBadge(this.number);

  final int number;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: -0.06,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      decoration: BoxDecoration(
        color: DialInColors.ink,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        '$number',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: DialInColors.cream,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.label,
    required this.onPressed,
    required this.child,
  });

  final String label;
  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, pressed) => SizedBox.square(
        dimension: 54,
        child: ChunkySurface(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          radius: double.infinity,
          shadowOffset: const Offset(3, 3),
          pressed: pressed,
          child: Center(child: ExcludeSemantics(child: child)),
        ),
      ),
    ),
  );
}
