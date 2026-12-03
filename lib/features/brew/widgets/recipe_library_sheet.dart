import 'dart:async';

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/selector_bar.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/saved_recipe.dart';
import 'package:dial_in/features/brew/filter_body.dart';
import 'package:dial_in/features/brew/filter_controller.dart';
import 'package:dial_in/features/brew/widgets/recipe_editor_sheet.dart';
import 'package:dial_in/features/brew/widgets/recipe_import.dart';
import 'package:dial_in/features/brew/widgets/recipe_share_sheet.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What to open once the library sheet is closed.
enum _Next { edit, paste, scan }

/// The recipe library (CLAUDE.md §6.2): a new recipe, imports, the user's
/// recipes and the templates. Picking one makes it the recipe for [bean]'s
/// filter brew; the editor and the imports open after the sheet closes.
Future<void> showRecipeLibrary(BuildContext context, {Bean? bean}) async {
  final next = await showModalBottomSheet<_Next>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => _LibrarySheet(bean: bean),
  );
  if (next == null || !context.mounted) return;
  if (next == _Next.edit) return showRecipeEditor(context, bean: bean);
  final import = next == _Next.paste ? pasteRecipe : scanRecipe;
  final recipe = await import(context);
  if (recipe == null || !context.mounted) return;
  await showRecipeImport(context, recipe);
}

class _LibrarySheet extends ConsumerWidget {
  const _LibrarySheet({required this.bean});

  final Bean? bean;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final provider = filterControllerProvider(bean?.id);
    final draft = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final saved = ref.watch(savedRecipesProvider).value ?? const [];
    final band = bean?.roastLevel.band;
    final nav = Navigator.of(context);

    Widget heading(String label) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 2),
      child: Text(label, style: text.titleMedium),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text(l10n.filterLibrary, style: text.headlineSmall),
          const SizedBox(height: 12),
          PickerRow(
            leading: const Icon(Icons.add_rounded, size: 28),
            title: l10n.filterNew,
            color: DialInColors.yellow,
            onTap: () {
              controller.use(FilterTemplate.v60.recipe(band));
              nav.pop(_Next.edit);
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ChunkyButton(
                  label: l10n.filterPaste,
                  color: DialInColors.latte,
                  expand: true,
                  leading: const Icon(Icons.content_paste_rounded),
                  onPressed: () => nav.pop(_Next.paste),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChunkyButton(
                  label: l10n.filterScan,
                  color: DialInColors.latte,
                  expand: true,
                  leading: const Icon(Icons.qr_code_scanner_rounded),
                  onPressed: () => nav.pop(_Next.scan),
                ),
              ),
            ],
          ),
          if (saved.isNotEmpty) heading(l10n.filterSaved),
          for (final s in saved) ...[
            const SizedBox(height: 10),
            PickerRow(
              leading: const RecipeBadge(size: 34),
              title: l10n.filterRecipeName(s.recipe),
              subtitle: l10n.filterRecipeSummary(s.recipe),
              selected: draft.savedId == s.id,
              onTap: () {
                controller.useSaved(s);
                nav.pop();
              },
              trailing: _SavedMenu(
                onEdit: () {
                  controller.useSaved(s);
                  nav.pop(_Next.edit);
                },
                onShare: () => unawaited(showRecipeShare(context, s.recipe)),
                onDelete: () => unawaited(_delete(context, ref, s)),
              ),
            ),
          ],
          heading(l10n.filterTemplates),
          for (final t in FilterTemplate.values) ...[
            const SizedBox(height: 10),
            Builder(
              builder: (context) {
                final recipe = t.recipe(band);
                return PickerRow(
                  leading: const RecipeBadge(
                    size: 34,
                    color: DialInColors.latte,
                  ),
                  title: l10n.filterRecipeName(recipe),
                  subtitle: l10n.filterRecipeSummary(recipe),
                  selected: draft.savedId == null && draft.recipe == recipe,
                  onTap: () {
                    controller.use(recipe);
                    nav.pop();
                  },
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    SavedRecipe saved,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final provider = filterControllerProvider(bean?.id);
    await ref.read(recipeRepositoryProvider).delete(saved.id);
    // The brew keeps the recipe, no longer linked to the deleted entry.
    final draft = ref.read(provider);
    if (draft.savedId == saved.id) {
      ref.read(provider.notifier).use(draft.recipe);
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.filterDeleted)));
  }
}

enum _Action { edit, share, delete }

class _SavedMenu extends StatelessWidget {
  const _SavedMenu({
    required this.onEdit,
    required this.onShare,
    required this.onDelete,
  });

  final VoidCallback onEdit;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    PopupMenuItem<_Action> item(_Action a, IconData icon, String label) =>
        PopupMenuItem(
          value: a,
          child: Row(
            children: [Icon(icon), const SizedBox(width: 12), Text(label)],
          ),
        );
    return PopupMenuButton<_Action>(
      icon: const Icon(Icons.more_vert_rounded, color: DialInColors.ink),
      onSelected: (a) => switch (a) {
        _Action.edit => onEdit(),
        _Action.share => onShare(),
        _Action.delete => onDelete(),
      },
      itemBuilder: (context) => [
        item(_Action.edit, Icons.tune_rounded, l10n.filterEdit),
        item(_Action.share, Icons.ios_share_rounded, l10n.filterShare),
        item(_Action.delete, Icons.delete_outline_rounded, l10n.actionDelete),
      ],
    );
  }
}
