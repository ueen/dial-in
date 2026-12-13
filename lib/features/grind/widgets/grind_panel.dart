import 'dart:async';

import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/roast_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/core/widgets/dial.dart';
import 'package:dial_in/core/widgets/round_icon_button.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/data/repositories/repositories.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grind_range.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grind_suggestion.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/features/grind/widgets/grinder_bar.dart';
import 'package:dial_in/features/grind/widgets/grinder_dial.dart';
import 'package:dial_in/features/grind/widgets/grinder_sheet.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// The grinder wheel for one bean (CLAUDE.md §16.3): the grinder selector,
/// the reading, the wheel with good settings as dots, and one suggestion
/// line with the history. The grind is set only by turning the wheel; a
/// tap on its cap goes back to the last setting, or the last saved one.
/// Brew saves the grind, so there is no Save here.
///
/// Used by the Grind screen and by the grind sheet in Brew, for the method
/// picked in Brew.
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

  /// The number shown above each dial: the click the wheel is on. A jump
  /// (cap, suggestion, history) moves [_ticks] at once, but the number
  /// waits for the wheel to spin there, click by click.
  final _shown = <int, int>{};
  Timer? _persist;
  ({int grinderId, int ticks})? _pending;

  /// Where each grinder was when this panel first showed it: a tap on the
  /// cap goes back there (see [capResetTarget]).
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

  List<Object?>? _derivedKey;
  ({List<DialMark> marks, GrindSuggestion? suggestion})? _derived;

  ({List<DialMark> marks, GrindSuggestion? suggestion}) _derive({
    required GrinderScale scale,
    required BrewMethod method,
    required Map<BrewMethod, List<GrindSetting>> saved,
    required List<Bean> beans,
  }) {
    final bean = widget.bean;
    final key = <Object?>[
      scale,
      method,
      bean.id,
      bean.roastLevel,
      beans,
      for (final m in BrewMethod.values) saved[m],
    ];
    final cached = _derived;
    final last = _derivedKey;
    if (cached != null &&
        last != null &&
        last.length == key.length &&
        Iterable<int>.generate(key.length).every(
          (i) => identical(last[i], key[i]) || last[i] == key[i],
        )) {
      return cached;
    }
    final roastOf = {for (final b in beans) b.id: b.roastLevel};
    // Only good grinds count (§16.4); tries stay in the history. Recent
    // ones make the range; old ones and strays fade, old strays go.
    final marks = <DialMark>[];
    final now = DateTime.now();
    for (final m in BrewMethod.values) {
      final good = saved[m]!.where((s) => s.good).toList();
      final spread = grindSpread(
        scale: scale,
        settings: good,
        now: now,
        roastOf: (id) => roastOf[id],
      );
      for (final s in good) {
        if (spread.hidden.contains(s.id)) continue;
        marks.add(
          DialMark(
            s.ticks,
            color: switch (m) {
              BrewMethod.espresso =>
                roastOf[s.beanId]?.color ?? DialInColors.roast,
              BrewMethod.filter => DialInColors.filter,
            },
            ring: m.index,
            faded: spread.faded.contains(s.id),
          ),
        );
      }
    }
    final suggestion = suggestGrind(
      scale: scale,
      history: saved[method]!,
      now: now,
      beanId: bean.id,
      roast: bean.roastLevel,
      roastOf: (id) => roastOf[id],
    );
    _derivedKey = key;
    return _derived = (marks: marks, suggestion: suggestion);
  }

  /// The wheel moved (a finger, or a spin passing a click).
  void _turn(Grinder g, int ticks) {
    final t = g.scale.snap(ticks);
    _shown[g.id] = t;
    _set(g, t);
  }

  /// Sends the wheel to [ticks]: it spins there, and the number follows it.
  void _jump(Grinder g, int ticks) => _set(g, g.scale.snap(ticks));

  void _set(Grinder g, int t) {
    if (t == _ticks[g.id]) {
      setState(() {});
      return;
    }
    setState(() => _ticks[g.id] = t);
    ref.read(workContextControllerProvider.notifier).dialed();
    _pending = (grinderId: g.id, ticks: t);
    _persist?.cancel();
    _persist = Timer(const Duration(milliseconds: 400), _flush);
  }

  /// Makes [ticks] the suggestion for this bean × grinder × method: saved
  /// as a plan, like a taste fix, so it is no good grind (no dot).
  Future<void> _pin(Grinder g, BrewMethod method, int ticks) async {
    _flush();
    await ref
        .read(grindSettingRepositoryProvider)
        .plan(
          beanId: widget.bean.id,
          grinderId: g.id,
          method: method,
          ticks: ticks,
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
      _shown.remove(grinder.id);
      _openedAt.remove(grinder.id);
      _scales[grinder.id] = scale;
    }
    final ticks = scale.snap(_ticks[grinder.id] ?? grinder.position);
    _openedAt[grinder.id] ??= ticks;
    final shown = _shown[grinder.id] ?? ticks;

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
    // The wheel rebuilds this panel on every click while it spins, so the
    // marks and the suggestion are only worked out again when their
    // inputs change.
    final derived = _derive(
      scale: scale,
      method: method,
      saved: saved,
      beans: beans,
    );
    final marks = derived.marks;
    final suggestion = derived.suggestion;
    final resetTo = capResetTarget(
      current: ticks,
      openedAt: _openedAt[grinder.id]!,
      history: [
        for (final s in [...history, ...saved[method]!]) scale.snap(s.ticks),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GrinderBar(grinder: grinder, onBeforeEdit: _flush),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            l10n.grind(scale, shown),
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
              onCapTap: resetTo == null ? null : () => _jump(grinder, resetTo),
              onGhostTap: suggestion == null
                  ? null
                  : () => _jump(grinder, suggestion.ticks),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _SuggestionLine(
                scale: scale,
                suggestion: suggestion,
                onSuggestion: suggestion?.ticks == shown,
                onApply: suggestion == null
                    ? null
                    : () => _jump(grinder, suggestion.ticks),
                onPin: () => unawaited(_pin(grinder, method, ticks)),
              ),
            ),
            const SizedBox(width: 8),
            RoundIconButton(
              icon: Icons.history_rounded,
              label: l10n.grindHistory,
              size: 48,
              onPressed: () => unawaited(
                _showHistory(
                  context,
                  scale: scale,
                  history: history,
                  onPick: (t) => _jump(grinder, t),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Where a tap on the cap turns the wheel: back to where it was when the
/// panel opened, or, when it has not moved, to the newest setting in
/// [history] (this bean first, then the grinder) that differs from it.
/// `null` when there is nowhere to go.
@visibleForTesting
int? capResetTarget({
  required int current,
  required int openedAt,
  required List<int> history,
}) {
  if (current != openedAt) return openedAt;
  return history.where((t) => t != current).firstOrNull;
}

/// One line under the wheel: the suggestion and where it comes from. A tap
/// on the line turns the wheel there; the round button makes the current
/// setting the suggestion instead.
class _SuggestionLine extends StatelessWidget {
  const _SuggestionLine({
    required this.scale,
    required this.suggestion,
    required this.onSuggestion,
    required this.onApply,
    required this.onPin,
  });

  final GrinderScale scale;
  final GrindSuggestion? suggestion;
  final bool onSuggestion;
  final VoidCallback? onApply;
  final VoidCallback onPin;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final suggestion = this.suggestion;
    // On the suggestion, the button shows a check and does nothing.
    final pin = RoundIconButton(
      icon: onSuggestion ? Icons.check_rounded : Icons.push_pin_rounded,
      label: onSuggestion ? l10n.grindOnSuggestion : l10n.grindPinSuggestion,
      size: 48,
      color: onSuggestion ? null : DialInColors.yellow,
      onPressed: onSuggestion ? () {} : onPin,
    );
    if (suggestion == null) {
      return SizedBox(
        height: 48,
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.grindLearnLine,
                style: text.bodySmall,
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ),
            const SizedBox(width: 8),
            pin,
          ],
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
      height: 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onSuggestion ? null : onApply,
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
                          TextSpan(text: '\n$source', style: text.bodySmall),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          pin,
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
