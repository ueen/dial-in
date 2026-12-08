import 'dart:async';

import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/selector_bar.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/features/grind/widgets/grinder_dial.dart';
import 'package:dial_in/features/grind/widgets/grinder_sheet.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The grinder selector, styled like the bean selector. Tapping it opens
/// the picker, where each grinder has its own settings button.
class GrinderBar extends ConsumerWidget {
  const GrinderBar({required this.grinder, this.onBeforeEdit, super.key});

  final Grinder grinder;

  /// Runs before a grinder's setup opens, e.g. to save the dial position.
  final VoidCallback? onBeforeEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SelectorBar(
      leading: GrinderSwatch(grinder: grinder, size: 40),
      label: l10n.grinderBarLabel,
      title: grinder.name,
      detail: l10n.grinderSummary(
        grinder.scale.firstNumber,
        grinder.scale.lastNumber,
        grinder.scale.stepsPerNumber,
      ),
      // Highlighted like the brew in Taste & Fix: the grinder is what the
      // wheel below belongs to.
      color: DialInColors.yellow,
      onPressed: () => unawaited(
        showGrinderPicker(context, ref, onBeforeEdit: onBeforeEdit),
      ),
    );
  }
}

/// A grinder's thumbnail: a little dial cap in its colour.
class GrinderSwatch extends StatelessWidget {
  const GrinderSwatch({required this.grinder, this.size = 32, super.key});

  final Grinder grinder;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: grinderColor(grinder),
      border: Border.all(color: DialInColors.ink, width: 2),
    ),
    alignment: const Alignment(0, -0.62),
    child: Container(
      width: size * 0.14,
      height: size * 0.3,
      decoration: BoxDecoration(
        color: DialInColors.ink,
        borderRadius: BorderRadius.circular(size),
      ),
    ),
  );
}

/// Picks the grinder all workflows use. "New grinder" and each row's
/// settings button open the grinder setup.
Future<void> showGrinderPicker(
  BuildContext context,
  WidgetRef ref, {
  VoidCallback? onBeforeEdit,
}) async {
  // The sheet pops with the grinder to edit, a new one (`null` inside), or
  // nothing when a grinder was picked or the sheet dismissed.
  final edit = await showModalBottomSheet<({Grinder? grinder})>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => const _GrinderPickerSheet(),
  );
  if (edit == null || !context.mounted) return;
  onBeforeEdit?.call();
  await showGrinderSheet(context, grinder: edit.grinder);
}

class _GrinderPickerSheet extends ConsumerWidget {
  const _GrinderPickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final grinders = ref.watch(grindersProvider).value ?? const <Grinder>[];
    final selectedId = ref.watch(selectedGrinderProvider)?.id;
    final nav = Navigator.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.75,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text(l10n.grinderPickerTitle, style: text.headlineSmall),
          const SizedBox(height: 12),
          PickerRow(
            leading: const Icon(Icons.add_rounded, size: 28),
            title: l10n.grinderNewTitle,
            color: DialInColors.yellow,
            onTap: () => nav.pop((grinder: null)),
          ),
          for (final g in grinders) ...[
            const SizedBox(height: 10),
            PickerRow(
              leading: GrinderSwatch(grinder: g),
              title: g.name,
              subtitle: l10n.grinderSummary(
                g.scale.firstNumber,
                g.scale.lastNumber,
                g.scale.stepsPerNumber,
              ),
              selected: g.id == selectedId,
              onTap: () {
                ref
                    .read(workContextControllerProvider.notifier)
                    .selectGrinder(g.id);
                nav.pop();
              },
              trailing: IconButton(
                tooltip: l10n.grindEditGrinder,
                icon: const Icon(Icons.tune_rounded, color: DialInColors.ink),
                onPressed: () => nav.pop((grinder: g)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
