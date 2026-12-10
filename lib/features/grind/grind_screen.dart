import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/grind/widgets/grind_panel.dart';
import 'package:dial_in/features/workflow/workflow_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Workflow 2 (CLAUDE.md §5.2): the grinder wheel. Needs a bean: without
/// any beans it sends the user to the Beans screen first.
class GrindScreen extends ConsumerWidget {
  const GrindScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final beans = ref.watch(beansProvider);
    final list = beans.value;
    // A bean that was just picked may not be in the list yet: only send the
    // user to Beans when nothing is picked either.
    final pickedId = ref.watch(
      workContextControllerProvider.select((c) => c.beanId),
    );
    if (list != null && list.isEmpty && pickedId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(Routes.beansForGrind);
      });
    }
    // Grind always works on a bean: fall back to the newest one.
    final selected = ref.watch(selectedBeanProvider);
    if (selected == null && list != null && list.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(workContextControllerProvider.notifier)
            .selectBean(list.first.id);
      });
    }
    final bean = selected ?? list?.firstOrNull;
    return WorkflowScaffold(
      workflow: Workflow.grind,
      beanRequired: true,
      body: bean == null
          ? const Center(child: CircularProgressIndicator())
          : GrindPanel(key: ValueKey(bean.id), bean: bean),
    );
  }
}
