import 'dart:async';

import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:dial_in/core/widgets/round_icon_button.dart';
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

/// The Beans workflow: every bag as a photo card and a round "+" to add
/// one.
///
/// The whole screen is the bean selector (CLAUDE.md §13): tapping a bean
/// picks it and moves on to Brew, or back to Grind when Grind sent us here,
/// so there is no "Next" button. The pencil on a card opens the editor.
/// Brewing without a bean is picked in the bean bar elsewhere.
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
      showNext: false,
      fab: RoundIconButton(
        icon: Icons.add_rounded,
        label: l10n.beanNew,
        size: 64,
        onPressed: () => unawaited(_add(context, ref)),
      ),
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
            itemCount: beans.length,
            itemBuilder: (context, i) {
              final b = beans[i];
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
                onEmpty: () => unawaited(
                  ref
                      .read(beanRepositoryProvider)
                      .update(b.id, b.draft.withEmpty(empty: !b.empty)),
                ),
              );
            },
          ),
          // Room to scroll the last cards out from under the "+".
          const SliverToBoxAdapter(child: SizedBox(height: 88)),
        ],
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
    this.onEmpty,
    this.selected = false,
    this.age,
    super.key,
  });

  final Bean bean;
  final bool selected;
  final BeanAge? age;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  /// Marks the bag empty (or full again).
  final VoidCallback? onEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final age = bean.empty ? null : this.age;
    // An empty bag fades to grey, still there to look up and pick.
    final card = Stack(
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
                      )
                    else if (bean.empty)
                      Text(l10n.beanEmpty, style: text.labelLarge),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (onEmpty != null)
          Positioned(
            top: 14,
            left: 14,
            child: _Badge(
              icon: Icons.local_mall_outlined,
              label: bean.empty ? l10n.beanNotEmpty : l10n.beanEmpty,
              onPressed: onEmpty!,
            ),
          ),
        Positioned(
          top: 14,
          right: 14,
          child: _Badge(
            icon: Icons.edit_rounded,
            label: l10n.beanEditTitle,
            onPressed: onEdit,
          ),
        ),
      ],
    );
    if (!bean.empty) return card;
    return Opacity(
      opacity: 0.6,
      child: ColorFiltered(colorFilter: _greyscale, child: card),
    );
  }

  static const _greyscale = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);
}

/// A small round button on a bean card's photo (empty, edit).
class _Badge extends StatelessWidget {
  const _Badge({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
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
        child: Icon(icon, size: 18, color: DialInColors.ink),
      ),
    ),
  );
}
