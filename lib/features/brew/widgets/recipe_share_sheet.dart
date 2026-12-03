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
  final name = l10n.filterRecipeName(recipe);
  final dripper = l10n.dripperName(recipe.dripper);
  return [
    if (name == dripper) name else '$name · $dripper',
    l10n.filterShareLine(
      l10n.tenths(recipe.doseDg),
      recipe.waterG,
      l10n.tenths(recipe.ratioX10),
      recipe.tempC,
    ),
    for (var i = 0; i < recipe.pours.length; i++)
      recipeStepLine(l10n, recipe, i),
    l10n.filterDrawdownHint(
      clockText(Duration(seconds: recipe.finishSeconds)),
    ),
    '',
    l10n.filterShareOpen(link),
  ].join('\n');
}

/// `0:45  Pulse 1 to 90 g (note)`.
String recipeStepLine(AppLocalizations l10n, FilterRecipe recipe, int i) {
  final p = recipe.pours[i];
  final name = l10n.pourName(recipe, i);
  final what = p.kind.addsWater ? l10n.filterStepTo(name, p.toGrams) : name;
  final note = p.note == null ? '' : ' (${p.note})';
  return '${clockText(Duration(seconds: p.atSeconds))}  $what$note';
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
    final messenger = ScaffoldMessenger.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.filterShareTitle, style: text.headlineSmall),
          const SizedBox(height: 2),
          Text(
            '${l10n.filterRecipeName(recipe)} · '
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
                size: 220,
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
          ChunkyButton(
            label: l10n.filterCopyLink,
            color: DialInColors.latte,
            expand: true,
            leading: const Icon(Icons.link_rounded),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: link));
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l10n.filterLinkCopied)));
            },
          ),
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
                      subject: l10n.filterRecipeName(recipe),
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
