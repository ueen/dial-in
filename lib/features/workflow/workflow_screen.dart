import 'package:dial_in/app/router.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/grind/dial_preview.dart';
import 'package:dial_in/features/workflow/workflow_style.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Phase 1 placeholder for each workflow. It already has the real frame
/// (header, body, "Next →" hand-off), so the flow can be walked end to end.
class WorkflowScreen extends StatelessWidget {
  const WorkflowScreen({required this.workflow, super.key});

  final Workflow workflow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(Routes.home)),
        title: Text(l10n.workflowTitle(workflow)),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: workflow == Workflow.grind
                        ? const DialPreview()
                        : Center(
                            child: ChunkyCard(
                              color: workflow.color,
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ComicIcon(workflow.icon, size: 120),
                                  const SizedBox(height: 16),
                                  Text(
                                    l10n.workflowHint(workflow),
                                    style: text.titleLarge,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.comingInPhase(workflow.phase),
                                    style: text.bodyMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),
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
