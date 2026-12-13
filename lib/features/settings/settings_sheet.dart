import 'dart:async';
import 'dart:convert';

import 'package:dial_in/app/state/app_settings.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/selector_bar.dart';
import 'package:dial_in/data/local/backup.dart';
import 'package:dial_in/data/local/data_reset.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/data/services/backup_files.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

const sourceUrl = 'https://github.com/ueen/dial-in';

Future<void> showSettings(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) => const SettingsSheet(),
);

/// Vibration, backup and where the code lives.
class SettingsSheet extends ConsumerStatefulWidget {
  const SettingsSheet({super.key});

  @override
  ConsumerState<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends ConsumerState<SettingsSheet> {
  bool _busy = false;

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final json = await Backup.export(ref.read(appDatabaseProvider));
      final day = DateTime.now().toIso8601String().substring(0, 10);
      await ref
          .read(backupFilesProvider)
          .save('dial-in-$day.json', utf8.encode(json));
    } on Object catch (e) {
      debugPrint('Export failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final bytes = await ref.read(backupFilesProvider).pick();
    if (bytes == null || !mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.filterEndSure),
        content: Text(l10n.settingsImportSure),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          ChunkyButton(
            label: l10n.settingsImportAction,
            color: DialInColors.orange,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    String message;
    try {
      await Backup.restore(
        ref.read(appDatabaseProvider),
        utf8.decode(bytes, allowMalformed: true),
      );
      // Selections and toggles come from the restored settings.
      ref
        ..invalidate(workContextControllerProvider)
        ..invalidate(hapticsOnProvider)
        ..invalidate(grindGuessOnProvider);
      message = l10n.settingsImportDone;
    } on BackupException catch (e) {
      message = e.problem == BackupProblem.tooNew
          ? l10n.settingsImportTooNew
          : l10n.settingsImportBad;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _reset() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final parts = await showDialog<Set<ResetPart>>(
      context: context,
      builder: (context) => const ResetDialog(),
    );
    if (parts == null || !mounted) return;
    setState(() => _busy = true);
    await DataReset.clear(ref.read(appDatabaseProvider), parts);
    // Whatever was picked and is gone is let go.
    final work = ref.read(workContextControllerProvider.notifier);
    if (parts.contains(ResetPart.beans)) work.selectBean(null);
    if (parts.contains(ResetPart.grind)) work.selectGrinder(null);
    if (parts.contains(ResetPart.brew)) work.selectBrew(null);
    if (!mounted) return;
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(l10n.settingsResetDone)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final haptics = ref.watch(hapticsOnProvider);
    final guess = ref.watch(grindGuessOnProvider);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.settingsTitle, style: text.titleLarge),
          const SizedBox(height: 12),
          PickerRow(
            leading: const Icon(Icons.vibration_rounded),
            title: l10n.settingsVibration,
            subtitle: l10n.settingsVibrationHint,
            trailing: Switch(
              value: haptics,
              activeTrackColor: DialInColors.yellow,
              activeThumbColor: DialInColors.ink,
              onChanged: (on) =>
                  ref.read(hapticsOnProvider.notifier).set(on: on),
            ),
            onTap: () => ref.read(hapticsOnProvider.notifier).set(on: !haptics),
          ),
          const SizedBox(height: 10),
          PickerRow(
            leading: const Icon(Icons.auto_awesome_outlined),
            title: l10n.settingsGrindGuess,
            subtitle: l10n.settingsGrindGuessHint,
            trailing: Switch(
              value: guess,
              activeTrackColor: DialInColors.yellow,
              activeThumbColor: DialInColors.ink,
              onChanged: (on) =>
                  ref.read(grindGuessOnProvider.notifier).set(on: on),
            ),
            onTap: () =>
                ref.read(grindGuessOnProvider.notifier).set(on: !guess),
          ),
          const SizedBox(height: 10),
          PickerRow(
            leading: const Icon(Icons.ios_share_rounded),
            title: l10n.settingsExport,
            subtitle: l10n.settingsExportHint,
            onTap: _busy ? () {} : () => unawaited(_export()),
          ),
          const SizedBox(height: 10),
          PickerRow(
            leading: const Icon(Icons.file_open_outlined),
            title: l10n.settingsImport,
            subtitle: l10n.settingsImportHint,
            onTap: _busy ? () {} : () => unawaited(_import()),
          ),
          const SizedBox(height: 10),
          PickerRow(
            leading: const Icon(Icons.restart_alt_rounded),
            title: l10n.settingsReset,
            subtitle: l10n.settingsResetHint,
            onTap: _busy ? () {} : () => unawaited(_reset()),
          ),
          const SizedBox(height: 10),
          PickerRow(
            leading: const Icon(Icons.code_rounded),
            title: l10n.settingsSource,
            subtitle: l10n.settingsSourceHint,
            trailing: const Icon(Icons.open_in_new_rounded),
            onTap: () => unawaited(
              launchUrl(
                Uri.parse(sourceUrl),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Picks what to reset (one home screen, or everything), says what goes,
/// and asks before it does. Pops the parts, or nothing.
class ResetDialog extends StatefulWidget {
  const ResetDialog({super.key});

  @override
  State<ResetDialog> createState() => _ResetDialogState();
}

class _ResetDialogState extends State<ResetDialog> {
  /// `null` is everything.
  ResetPart? _part;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String label(ResetPart? p) => switch (p) {
      ResetPart.beans => l10n.workflowBeans,
      ResetPart.grind => l10n.workflowGrind,
      ResetPart.brew => l10n.workflowBrew,
      ResetPart.taste => l10n.workflowTaste,
      null => l10n.settingsResetAll,
    };
    final what = switch (_part) {
      ResetPart.beans => l10n.settingsResetBeansWhat,
      ResetPart.grind => l10n.settingsResetGrindWhat,
      ResetPart.brew => l10n.settingsResetBrewWhat,
      ResetPart.taste => l10n.settingsResetTasteWhat,
      null => l10n.settingsResetAllWhat,
    };
    return AlertDialog(
      title: Text(l10n.settingsReset),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in [...ResetPart.values, null])
                ChoiceChip(
                  label: Text(label(p)),
                  selected: _part == p,
                  showCheckmark: false,
                  selectedColor: DialInColors.yellow,
                  onSelected: (_) => setState(() => _part = p),
                ),
            ],
          ),
          const SizedBox(height: 14),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topLeft,
            child: Text(what, key: ValueKey(_part)),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        ChunkyButton(
          label: l10n.settingsResetAction,
          color: DialInColors.orange,
          onPressed: () => Navigator.of(context).pop(
            _part == null ? ResetPart.values.toSet() : {_part!},
          ),
        ),
      ],
    );
  }
}
