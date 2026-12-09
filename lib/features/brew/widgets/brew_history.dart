import 'dart:async';

import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/round_icon_button.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/taste/taste_round.dart';
import 'package:dial_in/features/taste/taste_controller.dart';
import 'package:dial_in/features/taste/widgets/taste_cards.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// "Last brews" in Brew's app bar: a round archive button that opens the
/// last few brews of these beans × method (good ones starred) and their
/// taste rounds as a sheet.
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
    onPressed: () => unawaited(
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => BrewHistorySheet(beanId: beanId, method: method),
      ),
    ),
  );
}

/// The last brews of these beans × method, in the design of Taste & Fix's
/// old "Last rounds": each brew with its recipe, grind and time, and the
/// taste rounds that followed it nested below. Rounds tasted without a
/// brew stand on their own.
class BrewHistorySheet extends ConsumerWidget {
  const BrewHistorySheet({
    required this.beanId,
    required this.method,
    super.key,
  });

  final int? beanId;
  final BrewMethod method;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brews =
        ref.watch(brewHistoryProvider(beanId: beanId, method: method)).value ??
        const <Brew>[];
    final rounds =
        ref.watch(tasteHistoryProvider(beanId: beanId, method: method)).value ??
        const <TasteRound>[];
    final grinders = ref.watch(grindersProvider).value ?? const <Grinder>[];
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final time = DateFormat.MMMd(l10n.localeName).add_Hm();
    final entries = historyEntries(brews, rounds);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Text(l10n.brewHistory, style: text.headlineSmall),
        const SizedBox(height: 12),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(l10n.brewHistoryEmpty, style: text.bodyMedium),
          )
        else
          ChunkyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, entry) in entries.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 14),
                    child: switch (entry) {
                      BrewEntry(:final brew, :final rounds) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _BrewRow(
                            brew: brew,
                            detail: _detail(l10n, brew, grinders),
                            time: time.format(brew.brewedAt),
                          ),
                          for (final round in rounds)
                            Padding(
                              padding: const EdgeInsets.only(left: 30, top: 8),
                              child: TasteRoundRow(
                                round: round,
                                grinders: grinders,
                              ),
                            ),
                        ],
                      ),
                      RoundEntry(:final round) => TasteRoundRow(
                        round: round,
                        grinders: grinders,
                        time: time.format(round.tastedAt),
                      ),
                    },
                  ),
              ],
            ),
          ),
      ],
    );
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

/// A brew (star when good) with its recipe, grind and time.
class _BrewRow extends StatelessWidget {
  const _BrewRow({
    required this.brew,
    required this.detail,
    required this.time,
  });

  final Brew brew;
  final String? detail;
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
              if (detail case final d?) Text(d, style: text.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(time, style: text.bodySmall),
      ],
    );
  }
}

/// One line of the brew history.
sealed class HistoryEntry {
  const HistoryEntry(this.at);

  final DateTime at;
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
