import 'dart:async';

import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/roast_colors.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/core/widgets/selector_bar.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/features/beans/bean_editor_sheet.dart';
import 'package:dial_in/features/beans/widgets/bean_photo.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The bean selector at the top of Home and of every workflow except Beans
/// (where the whole screen is the selector). Tapping it opens the picker;
/// the choice is shared by all workflows.
class BeanBar extends ConsumerWidget {
  const BeanBar({
    this.beanRequired = false,
    this.detail,
    this.compact = false,
    super.key,
  });

  final bool beanRequired;

  /// Half the width (Brew's header): the roast level as the detail line.
  final bool compact;

  /// An extra line under the bean, e.g. the session on Home.
  final String? detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bean = ref.watch(selectedBeanProvider);
    return SelectorBar(
      leading: BeanSwatch(bean: bean, size: 42),
      label: l10n.beanBarLabel,
      title: bean == null ? l10n.beanNone : l10n.beanName(bean),
      detail:
          detail ??
          (compact && bean != null ? l10n.roastName(bean.roastLevel) : null),
      detailDot: bean?.roastLevel.color,
      dense: compact,
      onPressed: () => unawaited(
        showBeanPicker(context, ref, beanRequired: beanRequired),
      ),
    );
  }
}

/// A bean's thumbnail: its label photo, or a drawn bean in the roast colour
/// (faded when there is no bean).
class BeanSwatch extends StatelessWidget {
  const BeanSwatch({required this.bean, this.size = 32, super.key});

  final Bean? bean;
  final double size;

  @override
  Widget build(BuildContext context) {
    final b = bean;
    if (b == null) {
      return Opacity(
        opacity: 0.35,
        child: ComicIcon(ComicIconKind.bean, size: size),
      );
    }
    // No photo: the bean itself, in its roast colour.
    if (!b.hasPhoto) {
      return ComicIcon(
        ComicIconKind.bean,
        size: size,
        color: b.roastLevel.color,
      );
    }
    return SizedBox.square(
      dimension: size,
      child: BeanFrame(child: BeanPhoto(bean: b)),
    );
  }
}

/// Opens the bean picker sheet. Returns once a choice is made or dismissed;
/// "New bean" opens the editor and selects the bean it saves.
Future<void> showBeanPicker(
  BuildContext context,
  WidgetRef ref, {
  bool beanRequired = false,
}) async {
  final addNew = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _BeanPickerSheet(beanRequired: beanRequired),
  );
  if (addNew != true || !context.mounted) return;
  final created = await showBeanEditor(context);
  if (created == null || !context.mounted) return;
  ref.read(workContextControllerProvider.notifier).selectBean(created.id);
}

class _BeanPickerSheet extends ConsumerWidget {
  const _BeanPickerSheet({required this.beanRequired});

  final bool beanRequired;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final beans = ref.watch(beansProvider).value ?? const <Bean>[];
    final selectedId = ref.watch(selectedBeanProvider)?.id;
    final controller = ref.read(workContextControllerProvider.notifier);

    void pick(int? id) {
      controller.selectBean(id);
      Navigator.of(context).pop();
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.75,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text(l10n.beanPickerTitle, style: text.headlineSmall),
          const SizedBox(height: 12),
          PickerRow(
            leading: const Icon(Icons.add_rounded, size: 28),
            title: l10n.beanNew,
            color: DialInColors.yellow,
            onTap: () => Navigator.of(context).pop(true),
          ),
          // Only beans in the cupboard (and the picked one, even when
          // its bag is empty); "without beans" below them.
          for (final b in beans)
            if (!b.empty || b.id == selectedId) ...[
              const SizedBox(height: 10),
              Opacity(
                opacity: b.empty ? 0.5 : 1,
                child: PickerRow(
                  leading: BeanSwatch(bean: b),
                  title: l10n.beanName(b),
                  subtitle: b.empty
                      ? '${l10n.roastName(b.roastLevel)} · ${l10n.beanEmpty}'
                      : l10n.roastName(b.roastLevel),
                  selected: b.id == selectedId,
                  onTap: () => pick(b.id),
                ),
              ),
            ],
          if (!beanRequired) ...[
            const SizedBox(height: 10),
            PickerRow(
              leading: const BeanSwatch(bean: null),
              title: l10n.beanNone,
              subtitle: l10n.beanNoneHint,
              selected: selectedId == null,
              onTap: () => pick(null),
            ),
          ],
        ],
      ),
    );
  }
}
