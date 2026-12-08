import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// "Last brews" at the end of Brew: the recipe, grind and time of the last
/// few brews of these beans × method, good ones starred. Nothing before
/// the first brew.
class BrewHistoryCard extends ConsumerWidget {
  const BrewHistoryCard({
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
    if (brews.isEmpty) return const SizedBox.shrink();
    final grinders = ref.watch(grindersProvider).value ?? const <Grinder>[];
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final time = DateFormat.MMMd(l10n.localeName).add_Hm();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: ChunkyCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.brewHistory, style: text.titleLarge),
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
        ),
      ),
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
