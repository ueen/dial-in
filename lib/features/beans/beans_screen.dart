import 'dart:async';

import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/beans/bean_age.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/beans/bean_editor_sheet.dart';
import 'package:dial_in/features/beans/widgets/bean_photo.dart';
import 'package:dial_in/features/workflow/workflow_scaffold.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The Beans workflow: every bag as a photo card, plus "+ New bean".
///
/// The whole screen is the bean selector (CLAUDE.md §13): tapping a bean
/// picks it and moves on to Brew, or back to Grind when Grind sent us here.
/// The pencil on a card opens the editor.
class BeansScreen extends ConsumerWidget {
  const BeansScreen({this.needForGrind = false, super.key});

  /// Opened by Grind because there was no bean: show why, and go back to
  /// Grind once a bean exists.
  final bool needForGrind;

  void _pick(BuildContext context, WidgetRef ref, Bean bean) {
    ref.read(workContextControllerProvider.notifier).selectBean(bean.id);
    context.go(
      Routes.workflow(needForGrind ? Workflow.grind : Workflow.brew),
    );
  }

  /// "Without beans": clears the pick and moves on, like a bean would.
  void _pickNone(BuildContext context, WidgetRef ref) {
    ref.read(workContextControllerProvider.notifier).selectBean(null);
    context.go(Routes.workflow(Workflow.brew));
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final bean = await showBeanEditor(context);
    if (bean == null || !context.mounted) return;
    _pick(context, ref, bean);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final beans = ref.watch(beansProvider).value ?? const <Bean>[];
    final selected = ref.watch(selectedBeanProvider);
    final now = DateTime.now();
    return WorkflowScaffold(
      workflow: Workflow.beans,
      showBeanBar: false,
      body: CustomScrollView(
        slivers: [
          SliverList.list(
            children: [
              if (needForGrind) ...[
                ChunkyCard(
                  color: DialInColors.yellow,
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    l10n.beansNeededForGrind,
                    style: text.titleSmall,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(l10n.beansCount(beans.length), style: text.titleMedium),
              if (beans.isNotEmpty)
                Text(l10n.beansTapHint, style: text.bodySmall),
              const SizedBox(height: 12),
            ],
          ),
          SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.68,
            ),
            // Grind needs a bean, so it gets no "without beans" tile.
            itemCount: beans.length + (needForGrind ? 1 : 2),
            itemBuilder: (context, i) {
              if (i == 0) {
                return _ActionTile(
                  icon: Icons.add_rounded,
                  label: l10n.beanNew,
                  color: DialInColors.yellow,
                  onTap: () => unawaited(_add(context, ref)),
                );
              }
              if (!needForGrind && i == 1) {
                return _ActionTile(
                  key: const ValueKey('bean-none'),
                  icon: Icons.not_interested_rounded,
                  label: l10n.beanNone,
                  selected: selected == null,
                  onTap: () => _pickNone(context, ref),
                );
              }
              final b = beans[i - (needForGrind ? 1 : 2)];
              return BeanCard(
                bean: b,
                selected: b.id == selected?.id,
                age: BeanAge.of(
                  roastDate: b.roastDate,
                  roast: b.roastLevel,
                  now: now,
                ),
                onTap: () => _pick(context, ref, b),
                onEdit: () => unawaited(showBeanEditor(context, beanId: b.id)),
              );
            },
          ),
          // Room for the last card's shadow.
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
        ],
      ),
    );
  }
}

/// A tile beside the beans: "New bean", or "Without beans" (yellow when
/// no bean is picked).
class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.selected = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Fixed colour; without it the tile is a card, yellow when [selected].
  final Color? color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      semanticLabel: label,
      selected: selected,
      onPressed: onTap,
      builder: (context, pressed) => ChunkySurface(
        color:
            color ??
            (selected
                ? DialInColors.yellow
                : Theme.of(context).colorScheme.surfaceContainerLowest),
        radius: 14,
        pressed: pressed,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: DialInColors.ink),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: DialInFonts.display,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: DialInColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One bag: square photo (or flat bean), title, roast and freshness.
/// Yellow when it is the selected bean.
class BeanCard extends StatelessWidget {
  const BeanCard({
    required this.bean,
    required this.onTap,
    required this.onEdit,
    this.selected = false,
    this.age,
    super.key,
  });

  final Bean bean;
  final bool selected;
  final BeanAge? age;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final age = this.age;
    return Stack(
      children: [
        Positioned.fill(
          child: Pressable(
            semanticLabel: l10n.beanName(bean),
            selected: selected,
            onPressed: onTap,
            builder: (context, pressed) => ChunkySurface(
              color: selected
                  ? DialInColors.yellow
                  : Theme.of(context).colorScheme.surfaceContainerLowest,
              radius: 14,
              pressed: pressed,
              padding: const EdgeInsets.all(8),
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: BeanFrame(
                        radius: 9,
                        child: BeanPhoto(bean: bean),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.beanName(bean),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall,
                    ),
                    Text(
                      l10n.roastName(bean.roastLevel),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                    const Spacer(),
                    if (age != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FreshnessChip(age: age),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 14,
          right: 14,
          child: _EditBadge(
            label: l10n.beanEditTitle,
            onPressed: onEdit,
          ),
        ),
      ],
    );
  }
}

/// The round pencil on a bean card's photo.
class _EditBadge extends StatelessWidget {
  const _EditBadge({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    semanticLabel: label,
    onPressed: onPressed,
    builder: (context, pressed) => Tooltip(
      message: label,
      child: ChunkySurface(
        color: DialInColors.cream,
        radius: 999,
        shadowOffset: const Offset(2, 2),
        pressed: pressed,
        padding: const EdgeInsets.all(6),
        child: const Icon(
          Icons.edit_rounded,
          size: 18,
          color: DialInColors.ink,
        ),
      ),
    ),
  );
}
