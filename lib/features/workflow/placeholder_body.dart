import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/workflow/workflow_style.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Body for workflows that arrive in a later phase.
class PlaceholderBody extends StatelessWidget {
  const PlaceholderBody({required this.workflow, super.key});

  final Workflow workflow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Center(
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
    );
  }
}
