import 'dart:async';

import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/features/beans/widgets/bean_photo.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The bean selector at the top of Home and of every workflow except Beans
/// (where the whole screen is the selector). Tapping it opens the picker;
/// the choice is shared by all workflows.
class BeanBar extends ConsumerWidget {
  const BeanBar({this.beanRequired = false, this.detail, super.key});

  final bool beanRequired;

  /// An extra line under the bean, e.g. the session on Home.
  final String? detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bean = ref.watch(selectedBeanProvider);
    final text = Theme.of(context).textTheme;
    final name = bean == null ? l10n.beanNone : l10n.beanName(bean);
    final detail = this.detail;
    return Pressable(
      semanticLabel: [
        '${l10n.beanBarLabel}: $name',
        ?detail,
      ].join(', '),
      onPressed: () => unawaited(
        showBeanPicker(context, ref, beanRequired: beanRequired),
      ),
      builder: (context, pressed) => ChunkySurface(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        radius: 14,
        shadowOffset: const Offset(3, 3),
        pressed: pressed,
        padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
        child: ExcludeSemantics(
          child: Row(
            children: [
              BeanSwatch(bean: bean, size: 34),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.beanBarLabel, style: text.labelSmall),
                    Text(
                      name,
                      style: text.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (detail != null)
                      Text(
                        detail,
                        style: text.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              const Icon(Icons.unfold_more_rounded, color: DialInColors.ink),
            ],
          ),
        ),
      ),
    );
  }
}

/// A bean's thumbnail: its label photo, or a flat bean in the roast colour
/// (a faded outline when there is no bean).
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
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: DialInColors.ink, width: 2),
      ),
      child: BeanPhoto(bean: b),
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
  final created = await context.push<Bean>(Routes.beanNew);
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
          _PickerRow(
            leading: const Icon(Icons.add_rounded, size: 28),
            title: l10n.beanNew,
            color: DialInColors.yellow,
            onTap: () => Navigator.of(context).pop(true),
          ),
          if (!beanRequired) ...[
            const SizedBox(height: 10),
            _PickerRow(
              leading: const BeanSwatch(bean: null),
              title: l10n.beanNone,
              subtitle: l10n.beanNoneHint,
              selected: selectedId == null,
              onTap: () => pick(null),
            ),
          ],
          for (final b in beans) ...[
            const SizedBox(height: 10),
            _PickerRow(
              leading: BeanSwatch(bean: b),
              title: l10n.beanName(b),
              subtitle: l10n.roastName(b.roastLevel),
              selected: b.id == selectedId,
              onTap: () => pick(b.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.leading,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.selected = false,
    this.color,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Pressable(
      onPressed: onTap,
      selected: selected,
      semanticLabel: title,
      builder: (context, pressed) => ChunkySurface(
        color: selected
            ? DialInColors.yellow
            : color ?? Theme.of(context).colorScheme.surfaceContainerLowest,
        radius: 14,
        shadowOffset: selected ? const Offset(1, 1) : const Offset(3, 3),
        pressed: pressed,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: ExcludeSemantics(
          child: Row(
            children: [
              SizedBox(width: 36, child: Center(child: leading)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: DialInFonts.display,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                        color: DialInColors.ink,
                      ),
                    ),
                    if (subtitle != null)
                      Text(subtitle!, style: text.bodySmall),
                  ],
                ),
              ),
              if (selected) const Icon(Icons.check_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
