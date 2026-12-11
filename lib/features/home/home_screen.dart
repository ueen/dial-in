import 'dart:async';
import 'dart:math' as math;

import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/app_mark.dart';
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
                      const AppMark(),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.appTitle,
                          style: text.displaySmall,
                          semanticsLabel:
                              '${l10n.appTitle}. ${l10n.homeTagline}',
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
                        const gap = 16.0;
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

  /// Height of the cream label band at the bottom.
  static const band = 62.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final title = l10n.workflowTitle(workflow);
    return ChunkyCard(
      color: workflow.color,
      semanticLabel: title,
      padding: EdgeInsets.zero,
      band: (band, DialInColors.paper),
      onTap: () => context.go(Routes.workflow(workflow)),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) {
                  final size = math.min(c.maxWidth - 20, c.maxHeight - 14);
                  return CustomPaint(
                    painter: _FloorPainter(workflow.floor),
                    child: Center(
                      child: ComicIcon(
                        workflow.icon,
                        size: size.clamp(32, 160),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              height: band,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 9, 12, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                      style: text.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: DialInColors.caramel,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The flat ellipse under a tile's symbol, cut by the label band.
class _FloorPainter extends CustomPainter {
  const _FloorPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = math.min(size.width * 0.86, size.height * 1.2);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawOval(
        Rect.fromCenter(
          center: Offset(size.width / 2, size.height - 6),
          width: w,
          height: w * 0.27,
        ),
        Paint()..color = color,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_FloorPainter old) => old.color != color;
}
