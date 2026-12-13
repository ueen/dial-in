import 'dart:async';

import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:dial_in/core/widgets/round_icon_button.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/taste/taste_round.dart';
import 'package:dial_in/features/beans/widgets/bean_bar.dart';
import 'package:dial_in/features/brew/espresso_controller.dart';
import 'package:dial_in/features/brew/filter_controller.dart';
import 'package:dial_in/features/taste/taste_controller.dart';
import 'package:dial_in/features/taste/widgets/taste_cards.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// "Last brews" in Brew's app bar: a round archive button that opens the
/// last brews of these beans × method (good ones starred) and their taste
/// rounds as a sheet.
class BrewHistoryButton extends StatelessWidget {
  const BrewHistoryButton({
    required this.beanId,
    required this.method,
    super.key,
  });

  final int? beanId;
  final BrewMethod method;

  @override
  Widget build(BuildContext context) => RoundIconButton(
    icon: Icons.inventory_2_outlined,
    label: context.l10n.brewHistory,
    size: 40,
    color: DialInColors.yellow,
    onPressed: () =>
        unawaited(showBrewHistory(context, beanId: beanId, method: method)),
  );
}

/// Opens [BrewHistorySheet]. A picked brew goes to [onPick]; without it,
/// its recipe and grind are loaded into Brew.
Future<void> showBrewHistory(
  BuildContext context, {
  required int? beanId,
  required BrewMethod method,
  ValueChanged<Brew>? onPick,
  int? currentId,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.75,
    ),
    child: BrewHistorySheet(
      beanId: beanId,
      method: method,
      onPick: onPick,
      currentId: currentId,
    ),
  ),
);

/// The last brews, each in its own card with its recipe, grind and time,
/// and the taste rounds that followed it nested inside. Rounds tasted
/// without a brew stand on their own.
///
/// Two chips filter it: the picked bean and the brew's method. Letting go
/// of one lists every bean's (or every method's) brews (remembered); the
/// list changes in place. Without a bean, every bean's brews are listed.
/// A tap on a brew hands it to [onPick], or loads its recipe, grinder and
/// grind into Brew (§21).
class BrewHistorySheet extends ConsumerWidget {
  const BrewHistorySheet({
    required this.beanId,
    required this.method,
    this.onPick,
    this.currentId,
    super.key,
  });

  final int? beanId;
  final BrewMethod method;
  final ValueChanged<Brew>? onPick;

  /// The brew being worked on, highlighted.
  final int? currentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final beanId = this.beanId;
    final filter = ref.watch(historyScopeProvider);
    final beanOn = beanId != null && filter.bean;
    final methodOn = filter.method;

    // Every filter is watched, so a chip only shows or hides cards.
    ({List<HistoryEntry> entries, bool ready}) scope({
      required bool bean,
      required bool method,
    }) {
      final m = method ? this.method : null;
      final brews = ref.watch(
        brewHistoryProvider(beanId: beanId, method: m, allBeans: !bean),
      );
      final rounds = ref.watch(
        tasteHistoryProvider(beanId: beanId, method: m, allBeans: !bean),
      );
      return (
        entries: historyEntries(
          brews.value ?? const [],
          rounds.value ?? const [],
        ),
        ready: brews.hasValue && rounds.hasValue,
      );
    }

    final current = scope(bean: beanOn, method: methodOn);
    final all = <String, HistoryEntry>{
      for (final e in current.entries) e.key: e,
    };
    for (final bean in [if (beanId != null) true, false]) {
      for (final method in [true, false]) {
        if (bean == beanOn && method == methodOn) continue;
        for (final e in scope(bean: bean, method: method).entries) {
          all.putIfAbsent(e.key, () => e);
        }
      }
    }
    final entries = all.values.toList()..sort((a, b) => b.at.compareTo(a.at));
    final shown = {for (final e in current.entries) e.key};

    final grinders = ref.watch(grindersProvider).value ?? const <Grinder>[];
    final beans = ref.watch(beansProvider).value ?? const <Bean>[];
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final time = DateFormat.MMMd(l10n.localeName).add_Hm();
    final bean = beans.where((b) => b.id == beanId).firstOrNull;
    String beanOf(Brew b) {
      final bean = beans.where((x) => x.id == b.beanId).firstOrNull;
      return bean == null ? l10n.beanNone : l10n.beanName(bean);
    }

    Widget card(HistoryEntry entry) => switch (entry) {
      BrewEntry(:final brew, :final rounds) => ChunkyCard(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
        color: brew.id == currentId ? DialInColors.yellow : null,
        semanticLabel: l10n.brewHistoryLoad,
        onTap: () => _pick(context, ref, brew),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _BrewRow(
              brew: brew,
              detail: [
                if (!methodOn) l10n.methodName(brew.method),
                if (!beanOn) beanOf(brew),
                ?_detail(l10n, brew, grinders),
              ].join(' · '),
              time: time.format(brew.brewedAt),
            ),
            for (final round in rounds)
              Padding(
                padding: const EdgeInsets.only(left: 30, top: 8),
                child: TasteRoundRow(round: round, grinders: grinders),
              ),
          ],
        ),
      ),
      RoundEntry(:final round) => ChunkyCard(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: TasteRoundRow(
          round: round,
          grinders: grinders,
          time: time.format(round.tastedAt),
        ),
      ),
    };

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Text(l10n.brewHistory, style: text.headlineSmall),
        const SizedBox(height: 8),
        // The filter, shown so a short list never hides other brews.
        // Two selector-like toggles, side by side: on (yellow) by default.
        Row(
          children: [
            if (bean != null) ...[
              Expanded(
                child: _ScopeChip(
                  key: const ValueKey('history-bean'),
                  label: l10n.beanName(bean),
                  symbol: BeanSwatch(bean: bean, size: 30),
                  selected: filter.bean,
                  onSelected: (on) => ref
                      .read(historyScopeProvider.notifier)
                      .set((bean: on, method: filter.method)),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: _ScopeChip(
                key: const ValueKey('history-method'),
                label: l10n.methodName(method),
                symbol: ComicIcon(
                  ComicIconKind.cup,
                  size: 28,
                  color: method == BrewMethod.filter
                      ? DialInColors.water
                      : null,
                ),
                selected: filter.method,
                onSelected: (on) => ref.read(historyScopeProvider.notifier).set(
                  (bean: filter.bean, method: on),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (current.ready && shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(l10n.brewHistoryEmpty, style: text.bodyMedium),
          ),
        for (final entry in entries)
          _Reveal(
            key: ValueKey(entry.key),
            visible: shown.contains(entry.key),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: card(
                shown.contains(entry.key)
                    ? current.entries.firstWhere((e) => e.key == entry.key)
                    : entry,
              ),
            ),
          ),
      ],
    );
  }

  /// Hands [brew] to [onPick], or loads its recipe, grinder and grind into
  /// the brew being prepared (for the picked bean); closes the sheet.
  void _pick(BuildContext context, WidgetRef ref, Brew brew) {
    Navigator.of(context).pop();
    if (onPick case final pick?) return pick(brew);
    final work = ref.read(workContextControllerProvider.notifier);
    if (brew.espresso case final r?) {
      ref.read(espressoControllerProvider(beanId).notifier).load(r);
    } else if (brew.filter case final r?) {
      ref.read(filterControllerProvider(beanId).notifier).use(r);
    }
    unawaited(work.useGrindOf(brew));
  }

  /// `2.1 · Comandante · 28.4 s`.
  static String? _detail(
    AppLocalizations l10n,
    Brew brew,
    List<Grinder> grinders,
  ) {
    final grinder = grinders.where((g) => g.id == brew.grinderId).firstOrNull;
    final ticks = brew.grindTicks;
    final time = brew.shotTime;
    final parts = [
      if (grinder != null && ticks != null)
        '${l10n.grind(grinder.scale, ticks)} · ${grinder.name}',
      if (time != null)
        l10n.brewSeconds((time.inMilliseconds / 1000).toStringAsFixed(1)),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}

/// A filter chip of the history: on (yellow) or let go.
class _ScopeChip extends StatelessWidget {
  const _ScopeChip({
    required this.label,
    required this.symbol,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final String label;
  final Widget symbol;
  final bool selected;
  final ValueChanged<bool> onSelected;

  static const _well = 38.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Pressable(
      semanticLabel: label,
      selected: selected,
      onPressed: () => onSelected(!selected),
      builder: (context, pressed) => ChunkySurface(
        color: selected ? DialInColors.yellow : DialInColors.paper,
        radius: 14,
        shadowOffset: const Offset(3, 3),
        pressed: pressed,
        swash: 0,
        padding: const EdgeInsets.fromLTRB(6, 6, 10, 6),
        child: ExcludeSemantics(
          child: Row(
            children: [
              SizedBox.square(
                dimension: _well,
                child: ChunkySurface(
                  color: DialInColors.sand,
                  radius: 10,
                  shadowOffset: Offset.zero,
                  depth: SurfaceDepth.flat,
                  swash: 0,
                  child: Center(
                    // Let go: the symbol fades with the card.
                    child: Opacity(opacity: selected ? 1 : 0.45, child: symbol),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium?.copyWith(
                    height: 1.1,
                    color: selected
                        ? null
                        : DialInColors.ink.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows or hides a card of the list: it fades, then the gap closes (and
/// the other way round).
class _Reveal extends StatelessWidget {
  const _Reveal({required this.visible, required this.child, super.key});

  final bool visible;
  final Widget child;

  static const _duration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: _duration,
    curve: Curves.easeOutCubic,
    alignment: Alignment.topCenter,
    child: AnimatedSwitcher(
      duration: _duration,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      child: visible
          ? KeyedSubtree(key: const ValueKey(true), child: child)
          : const SizedBox(key: ValueKey(false), width: double.infinity),
    ),
  );
}

/// A brew (star when good) with its recipe, grind and time.
class _BrewRow extends StatelessWidget {
  const _BrewRow({
    required this.brew,
    required this.detail,
    required this.time,
  });

  final Brew brew;
  final String detail;
  final String time;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        SizedBox(
          width: 20,
          child: brew.isGood
              ? Icon(
                  Icons.star_rounded,
                  size: 20,
                  color: DialInColors.ink,
                  semanticLabel: l10n.brewHistoryGood,
                )
              : const Icon(Icons.circle, size: 7, color: DialInColors.ink),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.recipeSummary(brew.recipe), style: text.titleSmall),
              if (detail.isNotEmpty) Text(detail, style: text.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(time, style: text.bodySmall),
        const SizedBox(width: 4),
        const Icon(Icons.chevron_right_rounded, size: 20),
      ],
    );
  }
}

/// One line of the brew history.
sealed class HistoryEntry {
  const HistoryEntry(this.at);

  final DateTime at;

  /// Stays the same while the list is filtered.
  String get key => switch (this) {
    BrewEntry(:final brew) => 'brew-${brew.id}',
    RoundEntry(:final round) => 'round-${round.id}',
  };
}

/// A brew and the taste rounds that followed it, oldest round first.
final class BrewEntry extends HistoryEntry {
  BrewEntry(this.brew, this.rounds) : super(brew.brewedAt);

  final Brew brew;
  final List<TasteRound> rounds;
}

/// A round tasted without one of the listed brews.
final class RoundEntry extends HistoryEntry {
  RoundEntry(this.round) : super(round.tastedAt);

  final TasteRound round;
}

/// [brews] and [rounds] (both newest first) as one timeline, newest
/// first. Rounds go under their brew; a round without a listed brew is
/// kept only if it is newer than the oldest listed brew, so the history
/// does not reach further back than the brews do.
@visibleForTesting
List<HistoryEntry> historyEntries(
  List<Brew> brews,
  List<TasteRound> rounds,
) {
  final ids = {for (final b in brews) b.id};
  final oldest = brews.isEmpty ? null : brews.last.brewedAt;
  final entries = <HistoryEntry>[
    for (final b in brews)
      BrewEntry(b, [
        for (final r in rounds.reversed)
          if (r.brewId == b.id) r,
      ]),
    for (final r in rounds)
      if (!ids.contains(r.brewId) &&
          (oldest == null || !r.tastedAt.isBefore(oldest)))
        RoundEntry(r),
  ]..sort((a, b) => b.at.compareTo(a.at));
  return entries;
}
