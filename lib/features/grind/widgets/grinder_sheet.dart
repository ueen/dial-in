import 'dart:async';

import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/number_stepper.dart';
import 'package:dial_in/core/widgets/pill_toggle.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/features/grind/widgets/grinder_ruler.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Add a grinder, or edit [grinder]. The sheet only asks for what the dial
/// looks like: a name, the first and last big number (either end of the
/// ruler), the clicks from one number to the next (below the ruler) and
/// which way grinds finer. Saved settings keep their reading when the
/// numbers change.
/// Where espresso or filter sits is learned from saved settings.
Future<void> showGrinderSheet(BuildContext context, {Grinder? grinder}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => GrinderSheet(grinder: grinder),
    );

class GrinderSheet extends ConsumerStatefulWidget {
  const GrinderSheet({this.grinder, super.key});

  /// `null` for a new grinder.
  final Grinder? grinder;

  @override
  ConsumerState<GrinderSheet> createState() => _GrinderSheetState();
}

class _GrinderSheetState extends ConsumerState<GrinderSheet> {
  late final _name = TextEditingController(text: widget.grinder?.name);
  late GrinderScale _scale = widget.grinder?.scale ?? const GrinderScale();

  bool get _isNew => widget.grinder == null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _set(GrinderScale Function(GrinderScale s) change) =>
      setState(() => _scale = change(_scale));

  /// A grinder needs a name; there is no default (CLAUDE.md §17).
  bool get _named => _name.text.trim().isNotEmpty;

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final draft =
        (widget.grinder ??
                Grinder(id: Grinder.unsaved, name: '', scale: _scale))
            .copyWith(
              name: name,
              scale: _scale,
            );
    final saved = await ref.read(grinderRepositoryProvider).save(draft);
    ref.read(workContextControllerProvider.notifier).selectGrinder(saved.id);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final g = widget.grinder!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.grinderDeleteTitle(g.name)),
        content: Text(l10n.grinderDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          ChunkyButton(
            label: l10n.actionDelete,
            color: DialInColors.orange,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(grinderRepositoryProvider).delete(g.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final s = _scale;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isNew ? l10n.grinderNewTitle : l10n.grinderEditTitle,
                        style: text.headlineSmall,
                      ),
                    ),
                    if (!_isNew)
                      IconButton(
                        tooltip: l10n.actionDelete,
                        onPressed: () => unawaited(_delete()),
                        icon: const Icon(Icons.delete_outline_rounded),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.grinderName,
                    hintText: l10n.grinderNameHint,
                  ),
                ),
                const SizedBox(height: 16),
                ChunkySurface(
                  color: Theme.of(context).colorScheme.surfaceContainerLowest,
                  radius: 14,
                  shadowOffset: const Offset(2, 2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 8,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          NumberStepper(
                            direction: Axis.vertical,
                            value: s.firstNumber,
                            max: s.lastNumber - 1,
                            semanticLabel: l10n.grinderFirstNumber,
                            onChanged: (v) =>
                                _set((s) => s.copyWith(firstNumber: v)),
                          ),
                          Expanded(
                            child: GrinderRuler(scale: s),
                          ),
                          NumberStepper(
                            direction: Axis.vertical,
                            value: s.lastNumber,
                            min: s.firstNumber + 1,
                            max: GrinderScale.maxNumber,
                            semanticLabel: l10n.grinderLastNumber,
                            onChanged: (v) =>
                                _set((s) => s.copyWith(lastNumber: v)),
                          ),
                        ],
                      ),
                      // The opposite arrow flips which way grinds finer.
                      Semantics(
                        label: l10n.grinderFlipFinerSemantics(
                          s.higherIsFiner
                              ? l10n.grinderFinerLower
                              : l10n.grinderFinerHigher,
                        ),
                        excludeSemantics: true,
                        child: ChunkyButton(
                          label: l10n.grinderFlipFiner,
                          color: DialInColors.latte,
                          leading: Icon(
                            s.higherIsFiner
                                ? Icons.arrow_back_rounded
                                : Icons.arrow_forward_rounded,
                          ),
                          onPressed: () => _set(
                            (s) => s.copyWith(higherIsFiner: !s.higherIsFiner),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ExcludeSemantics(
                  child: Text(
                    l10n.grinderSteps,
                    textAlign: TextAlign.center,
                    style: text.titleSmall,
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: NumberStepper(
                    value: s.stepsPerNumber,
                    min: 1,
                    max: GrinderScale.maxStepsPerNumber,
                    semanticLabel: l10n.grinderSteps,
                    onChanged: (v) =>
                        _set((s) => s.copyWith(stepsPerNumber: v)),
                  ),
                ),
                const SizedBox(height: 14),
                ExcludeSemantics(
                  child: Text(
                    l10n.grinderMotion,
                    textAlign: TextAlign.center,
                    style: text.titleSmall,
                  ),
                ),
                const SizedBox(height: 6),
                Semantics(
                  label: l10n.grinderMotion,
                  child: PillToggle<bool>(
                    options: [
                      PillOption(true, l10n.grinderContinuous),
                      PillOption(false, l10n.grinderStepped),
                    ],
                    selected: s.continuous,
                    onChanged: (v) => _set((s) => s.copyWith(continuous: v)),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  s.continuous
                      ? l10n.grinderContinuousHint
                      : l10n.grinderSteppedHint,
                  textAlign: TextAlign.center,
                  style: text.bodySmall,
                ),
                const SizedBox(height: 20),
                ChunkyButton(
                  label: l10n.actionSave,
                  size: ChunkyButtonSize.large,
                  expand: true,
                  onPressed: _named ? () => unawaited(_save()) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
