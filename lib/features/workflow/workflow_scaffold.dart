import 'package:dial_in/app/router.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/beans/widgets/bean_bar.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The frame every workflow shares: app bar, the bean selector on top
/// (CLAUDE.md §12.4), the body and the big "Next →" hand-off.
class WorkflowScaffold extends StatelessWidget {
  const WorkflowScaffold({
    required this.workflow,
    required this.body,
    this.beanRequired = false,
    this.actions,
    super.key,
  });

  final Workflow workflow;
  final Widget body;

  /// Hides "Without beans" in the picker (Grind needs a bean).
  final bool beanRequired;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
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
                  BeanBar(beanRequired: beanRequired),
                  const SizedBox(height: 12),
                  Expanded(child: body),
                  const SizedBox(height: 12),
                  ChunkyButton.next(
                    label: l10n.nextTo(l10n.workflowTitle(workflow.next)),
                    onPressed: () => context.go(Routes.workflow(workflow.next)),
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
