import 'dart:async';
import 'dart:math' as math;

import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/core/widgets/dial_cup_logo.dart';
import 'package:dial_in/core/widgets/settings_button.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/beans/bean_age.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/taste/taste_round.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/beans/widgets/bean_bar.dart';
import 'package:dial_in/features/settings/settings_sheet.dart';
import 'package:dial_in/features/taste/taste_controller.dart';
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
                      const DialCupLogo(),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.appTitle,
                          style: text.displaySmall,
                          semanticsLabel:
                              '${l10n.appTitle}. ${l10n.homeTagline}',
                        ),
                      ),
                      SettingsButton(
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
              // Clipped above the band's ink line, so neither the ground
              // nor a shadow paints over it.
              child: ClipRect(
                clipper: const _AboveBandLine(),
                child: CustomPaint(
                  painter: _GroundPainter(workflow.ground),
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final size = math
                          .min(c.maxWidth - 20, c.maxHeight - 14)
                          .clamp(32.0, 160.0);
                      return Center(
                        child: ComicIcon(
                          workflow.icon,
                          size: size,
                          shadow: true,
                        ),
                      );
                    },
                  ),
                ),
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
                    TileDetail(workflow: workflow),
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

/// The tile's top minus the band line's upper half (the line is centred
/// on the band's edge).
class _AboveBandLine extends CustomClipper<Rect> {
  const _AboveBandLine();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, 0, size.width, math.max(0, size.height - 1.5));

  @override
  bool shouldReclip(_AboveBandLine old) => false;
}

/// The darker ground under a tile's symbol: a wide, slightly soft ellipse
/// whose upper half shows above the label band.
class _GroundPainter extends CustomPainter {
  const _GroundPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height - 12),
        width: size.width * 0.87,
        height: math.min(40, size.height * 0.3),
      ),
      Paint()
        ..color = color
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
  }

  @override
  bool shouldRepaint(_GroundPainter old) => old.color != color;
}

/// The tile's one live line: where the picked bean stands in this
/// workflow, or the workflow's hint when there is nothing to show yet.
///
/// Beans: freshness and age, else how many bags. Grind: the newest setting
/// for the bean on the picked grinder. Brew: the newest recipe. Taste &
/// Fix: the newest fix. Brew and Taste & Fix look at every bean when none
/// is picked, as their histories do.
class TileDetail extends ConsumerWidget {
  const TileDetail({required this.workflow, super.key});

  final Workflow workflow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bean = ref.watch(selectedBeanProvider);
    final detail = switch (workflow) {
      Workflow.beans => _beans(ref, l10n, bean),
      Workflow.grind => _grind(ref, l10n, bean),
      Workflow.brew => _brew(ref, l10n, bean),
      Workflow.taste => _taste(ref, l10n, bean),
    };
    return Text(
      detail ?? l10n.workflowHint(workflow),
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: DialInColors.caramel,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  String? _beans(WidgetRef ref, AppLocalizations l10n, Bean? bean) {
    final age = bean == null
        ? null
        : BeanAge.of(
            roastDate: bean.roastDate,
            roast: bean.roastLevel,
            now: DateTime.now(),
          );
    if (age != null) {
      final name = l10n.freshnessName(age.freshness);
      return '$name · ${l10n.beanAgeShort(age.days)}';
    }
    final count = ref.watch(beansProvider).value?.length ?? 0;
    return count == 0 ? null : l10n.homeBeanBags(count);
  }

  String? _grind(WidgetRef ref, AppLocalizations l10n, Bean? bean) {
    if (bean == null) return l10n.homeGrindNeedsBean;
    final grinder = ref.watch(selectedGrinderProvider);
    if (grinder == null) return null;
    final settings =
        ref.watch(grinderHistoryProvider(grinderId: grinder.id)).value ??
        const <GrindSetting>[];
    final last = settings
        .where((s) => s.beanId == bean.id && !s.planned)
        .firstOrNull;
    if (last == null) return null;
    return l10n.homeGrindAt(
      l10n.grind(grinder.scale, last.ticks),
      grinder.name,
    );
  }

  String? _brew(WidgetRef ref, AppLocalizations l10n, Bean? bean) {
    final brews =
        ref
            .watch(
              brewHistoryProvider(
                beanId: bean?.id,
                method: null,
                allBeans: bean == null,
              ),
            )
            .value ??
        const <Brew>[];
    final last = brews.firstOrNull;
    if (last == null) return null;
    final what = switch (last.recipe) {
      final FilterRecipe r when r.name.trim().isNotEmpty => r.name.trim(),
      final r => l10n.recipeSummary(r),
    };
    return l10n.homeLast(what);
  }

  String? _taste(WidgetRef ref, AppLocalizations l10n, Bean? bean) {
    final rounds =
        ref
            .watch(
              tasteHistoryProvider(
                beanId: bean?.id,
                method: null,
                allBeans: bean == null,
              ),
            )
            .value ??
        const <TasteRound>[];
    final last = rounds.firstOrNull;
    return last == null ? null : l10n.homeLast(l10n.fixActionName(last.action));
  }
}
