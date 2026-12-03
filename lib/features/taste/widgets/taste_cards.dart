import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/domain/taste/taste_round.dart';
import 'package:dial_in/features/taste/widgets/taste_grid.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// How to tell sour from bitter (the cheat sheet; a tip card only, §16.7).
class TasteHelpCard extends StatelessWidget {
  const TasteHelpCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return ChunkyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.tasteHelpTitle, style: text.titleLarge),
          const SizedBox(height: 10),
          _HelpRow(
            label: l10n.tasteSour,
            body: l10n.tasteHelpSour,
            extraction: Extraction.sour,
          ),
          const SizedBox(height: 10),
          _HelpRow(
            label: l10n.tasteBitter,
            body: l10n.tasteHelpBitter,
            extraction: Extraction.bitter,
          ),
        ],
      ),
    );
  }
}

class _HelpRow extends StatelessWidget {
  const _HelpRow({
    required this.label,
    required this.body,
    required this.extraction,
  });

  final String label;
  final String body;
  final Extraction extraction;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 72,
        child: Align(
          alignment: Alignment.centerLeft,
          child: ChunkySurface(
            color: tasteColor(extraction),
            radius: double.infinity,
            shadowOffset: const Offset(2, 2),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: DialInFonts.display,
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: extraction == Extraction.bitter
                    ? DialInColors.cream
                    : DialInColors.ink,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(body, style: Theme.of(context).textTheme.bodyMedium),
      ),
    ],
  );
}

/// The rounds for this bean × method, newest first: "Sour · watery →
/// Grind finer 2.1 → 2" (§7).
class TasteHistoryCard extends StatelessWidget {
  const TasteHistoryCard({
    required this.rounds,
    required this.method,
    required this.grinders,
    super.key,
  });

  final List<TasteRound> rounds;
  final BrewMethod method;
  final List<Grinder> grinders;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final time = DateFormat.MMMd(l10n.localeName).add_Hm();
    return ChunkyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.tasteHistory, style: text.titleLarge),
          for (final round in rounds)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  _TasteDot(round.taste),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.tasteName(method, round.taste),
                          style: text.titleSmall,
                        ),
                        Text(_detail(context, round), style: text.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(time.format(round.tastedAt), style: text.bodySmall),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _detail(BuildContext context, TasteRound round) {
    final l10n = context.l10n;
    final action = l10n.fixActionName(round.action);
    if (round.action == FixAction.sweetSpot) return '$action ✓';
    final grinder = grinders.where((g) => g.id == round.grinderId).firstOrNull;
    final from = round.fromTicks;
    final to = round.toTicks;
    if (grinder == null || from == null || to == null) return '→ $action';
    final scale = grinder.scale;
    return '→ $action · ${l10n.grind(scale, from)} → ${l10n.grind(scale, to)}';
  }
}

/// The taste colour of a round; half sour, half bitter for channeling.
class _TasteDot extends StatelessWidget {
  const _TasteDot(this.taste);

  final Taste taste;

  @override
  Widget build(BuildContext context) {
    final (left, right) = switch (taste) {
      Channeling() => (DialInColors.lime, DialInColors.bitter),
      CupTaste(:final extraction) => (
        tasteColor(extraction),
        tasteColor(extraction),
      ),
    };
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(width: 2),
        gradient: LinearGradient(
          colors: [left, left, right, right],
          stops: const [0, 0.5, 0.5, 1],
        ),
      ),
    );
  }
}
