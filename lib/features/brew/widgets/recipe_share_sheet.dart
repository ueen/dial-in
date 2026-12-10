import 'dart:async';

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/recipe_codec.dart';
import 'package:dial_in/features/brew/widgets/pour_staircase.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

/// Where shared links point (CLAUDE.md §6.2): `SHARE_BASE` from the build's
/// dart-defines when set; else this web app's own address, or the app's
/// `dialin://` scheme on phones.
String recipeShareBase() {
  const configured = String.fromEnvironment('SHARE_BASE');
  if (configured.isNotEmpty) return configured;
  if (kIsWeb) return '${Uri.base.origin}${Uri.base.path}#/r/';
  return 'dialin://r/';
}

/// The recipe as plain text, readable in any messenger, with the link
/// that imports it at the end.
String recipeShareText(
  AppLocalizations l10n,
  FilterRecipe recipe,
  String link,
) {
  final method = BrewMethods.label(recipe.method);
  return [
    if (recipe.title == method) method else '${recipe.title} · $method',
    l10n.filterShareLine(
      l10n.tenths(recipe.doseDg),
      recipe.waterG,
      recipe.tempC,
    ),
    if (recipe.prep.isNotEmpty) recipe.fill(recipe.prep),
    for (var i = 0; i < recipe.steps.length; i++)
      recipeStepLine(l10n, recipe, i),
    '',
    l10n.filterShareOpen(link),
  ].join('\n');
}

/// `0:45  Pour 150 g slowly (0:30)`: when the step starts, what to do and
/// how long it takes.
String recipeStepLine(AppLocalizations l10n, FilterRecipe recipe, int i) {
  final s = recipe.steps[i];
  final start = clockText(Duration(seconds: recipe.startOf(i)));
  final to = s.toGrams != null && !FilterRecipe.hasAmount(s.text)
      ? ' · ${l10n.filterToGrams(s.toGrams!)}'
      : '';
  final length = clockText(Duration(seconds: s.seconds));
  return '$start  ${recipe.fill(s.text)}$to ($length)';
}

/// The share sheet: a QR code to scan from another phone, the link to
/// copy, and the text for the system share sheet. No backend: the whole
/// recipe travels in the link.
Future<void> showRecipeShare(BuildContext context, FilterRecipe recipe) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => _ShareSheet(recipe: recipe),
    );

class _ShareSheet extends StatelessWidget {
  const _ShareSheet({required this.recipe});

  final FilterRecipe recipe;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final link = RecipeCodec.link(recipe, recipeShareBase());
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.filterShareTitle, style: text.headlineSmall),
          const SizedBox(height: 2),
          Text(
            '${recipe.title} · '
            '${l10n.filterRecipeSummary(recipe)}',
            style: text.bodyMedium,
          ),
          const SizedBox(height: 16),
          Center(
            child: ChunkySurface(
              color: Colors.white,
              radius: 14,
              padding: const EdgeInsets.all(12),
              child: QrImageView(
                data: link,
                size: 260,
                padding: EdgeInsets.zero,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: DialInColors.ink,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: DialInColors.ink,
                ),
                semanticsLabel: l10n.filterShareTitle,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _CopyLinkButton(link: link),
          const SizedBox(height: 10),
          ChunkyButton(
            label: l10n.filterShareText,
            expand: true,
            leading: const Icon(Icons.ios_share_rounded),
            onPressed: () => unawaited(
              SharePlus.instance
                  .share(
                    ShareParams(
                      text: recipeShareText(l10n, recipe, link),
                      subject: recipe.title,
                    ),
                  )
                  .catchError((Object e) {
                    debugPrint('Share failed: $e');
                    return ShareResult.unavailable;
                  }),
            ),
          ),
        ],
      ),
    );
  }
}

/// Copies the link; a check on the button says it worked, no toast.
class _CopyLinkButton extends StatefulWidget {
  const _CopyLinkButton({required this.link});

  final String link;

  @override
  State<_CopyLinkButton> createState() => _CopyLinkButtonState();
}

class _CopyLinkButtonState extends State<_CopyLinkButton> {
  bool _copied = false;

  @override
  Widget build(BuildContext context) => ChunkyButton(
    label: context.l10n.filterCopyLink,
    color: DialInColors.latte,
    expand: true,
    leading: Icon(_copied ? Icons.check_rounded : Icons.link_rounded),
    onPressed: () async {
      await Clipboard.setData(ClipboardData(text: widget.link));
      unawaited(HapticFeedback.lightImpact());
      if (mounted) setState(() => _copied = true);
    },
  );
}
