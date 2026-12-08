import 'dart:async';

import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/roast_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/core/widgets/dial.dart';
import 'package:dial_in/core/widgets/number_stepper.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/data/repositories/repositories.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grind_suggestion.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/features/grind/widgets/grinder_bar.dart';
import 'package:dial_in/features/grind/widgets/grinder_dial.dart';
import 'package:dial_in/features/grind/widgets/grinder_sheet.dart';
import 'package:dial_in/features/workflow/brew_note.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// The grinder wheel for one bean (CLAUDE.md §16.3): the grinder selector,
/// the reading, the wheel with good settings as dots, one suggestion line,
/// and Save / Reset. The grind is set only by turning the wheel.
///
/// Used by the Grind screen and by the grind sheet in Brew. Saves for the
/// method picked in Brew.
class GrindPanel extends ConsumerStatefulWidget {
  const GrindPanel({required this.bean, super.key});

  final Bean bean;

  @override
  ConsumerState<GrindPanel> createState() => _GrindPanelState();
}

class _GrindPanelState extends ConsumerState<GrindPanel> {
  /// Where each grinder's dial is, in ticks by grinder id. The database
  /// copy is written a moment after the dial stops moving.
  final _ticks = <int, int>{};
  Timer? _persist;
  ({int grinderId, int ticks})? _pending;

  /// Where each grinder was when this panel first showed it: Reset goes
  /// back there when nothing was saved for the bean yet.
  final _openedAt = <int, int>{};

  /// The scale each cached position belongs to: when a grinder's setup is
  /// edited, the repository remaps its position, so the cache is dropped.
  final _scales = <int, GrinderScale>{};

  /// Held from the start: [dispose] flushes the last position, and `ref`
  /// can no longer be used there.
  late final GrinderRepository _grinders;

  @override
  void initState() {
    super.initState();
    _grinders = ref.read(grinderRepositoryProvider);
  }

  @override
  void dispose() {
    _flush();
    super.dispose();
  }

  void _flush() {
    _persist?.cancel();
    final p = _pending;
    _pending = null;
    if (p != null) unawaited(_grinders.setPosition(p.grinderId, p.ticks));
  }

  void _turn(Grinder g, int ticks) {
    final t = g.scale.snap(ticks);
    if (t == _ticks[g.id]) return;
    setState(() => _ticks[g.id] = t);
    _pending = (grinderId: g.id, ticks: t);
    _persist?.cancel();
    _persist = Timer(const Duration(milliseconds: 400), _flush);
  }

  Future<void> _save(Grinder g, BrewMethod method, int ticks) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    _flush();
    await ref
        .read(grindSettingRepositoryProvider)
        .add(
          beanId: widget.bean.id,
          grinderId: g.id,
          method: method,
          ticks: ticks,
        );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.grindSaved(
              l10n.grind(g.scale, ticks),
              l10n.beanName(widget.bean),
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final grinders = ref.watch(grindersProvider).value;
    final grinder = ref.watch(selectedGrinderProvider);
    final method = ref.watch(workContextControllerProvider).method;

    if (grinders == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (grinder == null) {
      return const Center(child: _NoGrinder());
    }

    final scale = grinder.scale;
    if (_scales[grinder.id] != scale) {
      _ticks.remove(grinder.id);
      _openedAt.remove(grinder.id);
      _scales[grinder.id] = scale;
    }
    final ticks = scale.snap(_ticks[grinder.id] ?? grinder.position);
    _openedAt[grinder.id] ??= ticks;

    final history =
        ref
            .watch(
              grindHistoryProvider(
                beanId: widget.bean.id,
                grinderId: grinder.id,
                method: method,
              ),
            )
            .value ??
        const <GrindSetting>[];
    final saved = {
      for (final m in BrewMethod.values)
        m:
            ref
                .watch(
                  grinderHistoryProvider(grinderId: grinder.id, method: m),
                )
                .value ??
            const <GrindSetting>[],
    };
    final beans = ref.watch(beansProvider).value ?? const <Bean>[];
    final roastOf = {for (final b in beans) b.id: b.roastLevel};
    // Only good grinds count (§16.4); tries stay in the history.
    final marks = [
      for (final m in BrewMethod.values)
        for (final s in saved[m]!.where((s) => s.good).take(_maxMarks))
          DialMark(
            s.ticks,
            color: switch (m) {
              BrewMethod.espresso =>
                roastOf[s.beanId]?.color ?? DialInColors.roast,
              BrewMethod.filter => DialInColors.water,
            },
            ring: m.index,
          ),
    ];
    final suggestion = suggestGrind(
      scale: scale,
      history: saved[method]!,
      beanId: widget.bean.id,
      roast: widget.bean.roastLevel,
      roastOf: (id) => roastOf[id],
    );
    final resetTo = history.isEmpty
        ? _openedAt[grinder.id]!
        : scale.snap(history.first.ticks);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GrinderBar(grinder: grinder, onBeforeEdit: _flush),
        BrewNoteCard(
          beanId: widget.bean.id,
          method: method,
          padding: const EdgeInsets.only(top: 8),
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            l10n.grind(scale, ticks),
            style: Theme.of(context).textTheme.displayMedium,
            maxLines: 1,
          ),
        ),
        Expanded(
          child: Center(
            child: GrinderDial(
              key: ValueKey(grinder.id),
              grinder: grinder,
              ticks: ticks,
              ghost: suggestion?.ticks,
              marks: marks,
              onChanged: (v) => _turn(grinder, v),
            ),
          ),
        ),
        const SizedBox(height: 6),
        _SuggestionLine(
          scale: scale,
          suggestion: suggestion,
          onSuggestion: suggestion?.ticks == ticks,
          onApply: suggestion == null
              ? null
              : () => _turn(grinder, suggestion.ticks),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ChunkyButton(
              label: l10n.grindReset,
              color: DialInColors.latte,
              leading: const Icon(Icons.undo_rounded),
              onPressed: resetTo == ticks
                  ? null
                  : () => _turn(grinder, resetTo),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ChunkyButton(
                label: l10n.grindSave(l10n.methodName(method)),
                leading: const Icon(Icons.bookmark_add_outlined),
                onPressed: () => unawaited(_save(grinder, method, ticks)),
              ),
            ),
            const SizedBox(width: 10),
            Tooltip(
              message: l10n.grindHistory,
              child: StepButton(
                icon: Icons.history_rounded,
                label: l10n.grindHistory,
                size: 52,
                onStep: () => unawaited(
                  _showHistory(
                    context,
                    scale: scale,
                    history: history,
                    onPick: (t) => _turn(grinder, t),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Enough dots to show a range without turning the face into noise.
const _maxMarks = 40;

/// One line under the wheel: the suggestion and where it comes from, with
/// "Set" to turn the wheel there.
class _SuggestionLine extends StatelessWidget {
  const _SuggestionLine({
    required this.scale,
    required this.suggestion,
    required this.onSuggestion,
    required this.onApply,
  });

  final GrinderScale scale;
  final GrindSuggestion? suggestion;
  final bool onSuggestion;
  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final suggestion = this.suggestion;
    if (suggestion == null) {
      return SizedBox(
        height: 40,
        child: Center(
          child: Text(
            l10n.grindLearnLine,
            style: text.bodySmall,
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ),
      );
    }
    final source = switch (suggestion.source) {
      SuggestionSource.thisBean => l10n.grindSourceThisBean,
      SuggestionSource.otherBeans => l10n.grindSourceOtherBeans(
        suggestion.basedOn,
      ),
    };
    return SizedBox(
      height: 40,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: DialInColors.ink, width: 2),
              color: DialInColors.ink.withValues(alpha: 0.15),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: l10n.grindSuggestion(
                      l10n.grind(scale, suggestion.ticks),
                    ),
                    style: text.titleSmall,
                  ),
                  TextSpan(text: ' · $source', style: text.bodySmall),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onSuggestion)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Semantics(
                label: l10n.grindOnSuggestion,
                child: const Icon(Icons.check_rounded),
              ),
            )
          else
            TextButton(
              onPressed: onApply,
              child: Text(l10n.grindApplySuggestion),
            ),
        ],
      ),
    );
  }
}

class _NoGrinder extends StatelessWidget {
  const _NoGrinder();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return ChunkyCard(
      color: DialInColors.yellow,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ComicIcon(ComicIconKind.dial, size: 96),
          const SizedBox(height: 12),
          Text(l10n.grindNoGrinderTitle, style: text.headlineSmall),
          const SizedBox(height: 6),
          Text(
            l10n.grindNoGrinderBody,
            style: text.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ChunkyButton(
            label: l10n.grindSetUpGrinder,
            color: DialInColors.cream,
            leading: const Icon(Icons.add_rounded),
            onPressed: () => unawaited(showGrinderSheet(context)),
          ),
        ],
      ),
    );
  }
}

Future<void> _showHistory(
  BuildContext context, {
  required GrinderScale scale,
  required List<GrindSetting> history,
  required ValueChanged<int> onPick,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final date = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_Hm();
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Text(l10n.grindHistory, style: text.headlineSmall),
        const SizedBox(height: 8),
        if (history.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(l10n.grindHistoryEmpty, style: text.bodyMedium),
          ),
        for (final s in history)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.grind(scale, s.ticks), style: text.titleLarge),
            subtitle: Text(date.format(s.savedAt)),
            leading: s.good
                ? Tooltip(
                    message: l10n.grindGood,
                    child: const Icon(Icons.star_rounded),
                  )
                : const SizedBox(width: 24),
            trailing: const Icon(Icons.north_west_rounded),
            onTap: () {
              onPick(s.ticks);
              Navigator.of(context).pop();
            },
          ),
      ],
    );
  },
);
