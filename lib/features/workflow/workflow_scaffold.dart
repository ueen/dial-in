import 'package:dial_in/app/router.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/beans/widgets/bean_bar.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The frame every workflow shares: app bar, the bean selector on top
/// (CLAUDE.md §12.4; not on Beans, §13), the body and the big "Next →"
/// hand-off, or a [bottom] of its own.
class WorkflowScaffold extends StatelessWidget {
  const WorkflowScaffold({
    required this.workflow,
    required this.body,
    this.beanRequired = false,
    this.showBeanBar = true,
    this.actions,
    this.bottom,
    this.header,
    this.showNext = true,
    this.fab,
    super.key,
  });

  final Workflow workflow;
  final Widget body;

  /// Hides "Without beans" in the picker (Grind needs a bean).
  final bool beanRequired;

  /// Beans is its own selector, so it has no bean bar.
  final bool showBeanBar;
  final List<Widget>? actions;

  /// Replaces the bean bar on top, e.g. Brew's bean + grind.
  final Widget? header;

  /// Replaces the "Next →" button, e.g. with Brew's Finish / Fix taste.
  final Widget? bottom;

  /// Beans has no "Next →": a picked bean moves on by itself.
  final bool showNext;

  /// A round action at the bottom right, e.g. Beans' "+".
  final Widget? fab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // While typing (a value, a note), the buttons at the bottom step aside
    // instead of riding up on the keyboard.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      floatingActionButton: fab,
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(Routes.home)),
        title: Text(l10n.workflowTitle(workflow)),
        actions: actions,
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (header != null || showBeanBar) ...[
                    header ?? BeanBar(beanRequired: beanRequired),
                    const SizedBox(height: 12),
                  ],
                  Expanded(child: body),
                  if ((bottom != null || showNext) && !typing) ...[
                    const SizedBox(height: 12),
                    bottom ??
                        ChunkyButton.next(
                          label: l10n.nextTo(
                            l10n.workflowTitle(workflow.next),
                          ),
                          onPressed: () =>
                              context.go(Routes.workflow(workflow.next)),
                        ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
