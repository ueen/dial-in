import 'dart:async';

import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/brew/espresso_controller.dart';
import 'package:dial_in/features/brew/filter_controller.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Finish (home, the grind counts as good) or Fix taste (§16.5), for
/// either method.
class BrewActions extends ConsumerWidget {
  const BrewActions({
    required this.bean,
    required this.method,
    super.key,
  });

  final Bean? bean;
  final BrewMethod method;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: ChunkyButton(
            label: l10n.brewFinish,
            size: ChunkyButtonSize.large,
            expand: true,
            leading: const Icon(Icons.check_rounded),
            onPressed: () =>
                unawaited(_save(context, ref, BrewOutcome.finished)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ChunkyButton(
            label: l10n.brewFixTaste,
            color: DialInColors.latte,
            size: ChunkyButtonSize.large,
            expand: true,
            onPressed: () =>
                unawaited(_save(context, ref, BrewOutcome.tasting)),
          ),
        ),
      ],
    );
  }

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    BrewOutcome outcome,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final bean = this.bean;
    // A grind belongs to beans: without beans, only the recipe is kept.
    final grinder = bean == null ? null : ref.read(selectedGrinderProvider);
    final brew = await switch (method) {
      BrewMethod.espresso =>
        ref
            .read(espressoControllerProvider(bean?.id).notifier)
            .save(outcome, grinder: grinder),
      BrewMethod.filter =>
        ref
            .read(filterControllerProvider(bean?.id).notifier)
            .save(outcome, grinder: grinder),
    };
    switch (outcome) {
      case BrewOutcome.finished:
        final ticks = brew.grindTicks;
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                bean != null && grinder != null && ticks != null
                    ? l10n.brewFinished(
                        l10n.grind(grinder.scale, ticks),
                        l10n.beanName(bean),
                      )
                    : l10n.brewFinishedPlain,
              ),
            ),
          );
        router.go(Routes.home);
      case BrewOutcome.tasting:
        router.go(Routes.workflow(Workflow.taste));
    }
  }
}
