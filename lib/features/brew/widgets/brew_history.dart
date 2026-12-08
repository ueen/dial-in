import 'dart:async';

import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/round_icon_button.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// "Last brews" in Brew's app bar: a round button that opens the last few
/// brews of these beans × method (good ones starred) as a sheet.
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
    icon: Icons.history_rounded,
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

/// The recipe, grind and time of each of the last brews.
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
    final grinders = ref.watch(grindersProvider).value ?? const <Grinder>[];
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final time = DateFormat.MMMd(l10n.localeName).add_Hm();
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Text(l10n.brewHistory, style: text.headlineSmall),
        if (brews.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(l10n.brewHistoryEmpty, style: text.bodyMedium),
          ),
        for (final brew in brews)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  child: brew.isGood
                      ? Icon(
                          Icons.star_rounded,
                          size: 20,
                          color: DialInColors.ink,
                          semanticLabel: l10n.brewHistoryGood,
                        )
                      : const Icon(
                          Icons.circle,
                          size: 7,
                          color: DialInColors.ink,
                        ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.recipeSummary(brew.recipe),
                        style: text.titleSmall,
                      ),
                      if (_detail(l10n, brew, grinders) case final d?)
                        Text(d, style: text.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(time.format(brew.brewedAt), style: text.bodySmall),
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
