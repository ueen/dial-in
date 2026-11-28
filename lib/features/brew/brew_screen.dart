import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/widgets/pill_toggle.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/workflow/placeholder_body.dart';
import 'package:dial_in/features/workflow/workflow_scaffold.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Workflow 3 (CLAUDE.md §6). Espresso or filter is picked here, and drives
/// what Grind saves and what Taste & Fix suggests. The recipes arrive in
/// Phase 4 (espresso) and 6 (filter).
class BrewScreen extends ConsumerWidget {
  const BrewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final method = ref.watch(workContextControllerProvider).method;
    return WorkflowScaffold(
      workflow: Workflow.brew,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PillToggle<BrewMethod>(
            options: [
              for (final m in BrewMethod.values)
                PillOption(m, l10n.methodName(m)),
            ],
            selected: method,
            onChanged: ref
                .read(workContextControllerProvider.notifier)
                .selectMethod,
          ),
          const Expanded(child: PlaceholderBody(workflow: Workflow.brew)),
        ],
      ),
    );
  }
}
