import 'dart:async';
import 'dart:typed_data';

import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/round_icon_button.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/data/services/photo_picker.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/recipe_codec.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/brew/filter_controller.dart';
import 'package:dial_in/features/brew/widgets/pour_staircase.dart';
import 'package:dial_in/features/brew/widgets/recipe_share_sheet.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_zxing/scanner.dart';
import 'package:go_router/go_router.dart';

/// Asks for a pasted link or message and reads the recipe in it; `null`
/// when cancelled. The recipe is read while typing, so a wrong paste says
/// so at once.
Future<FilterRecipe?> pasteRecipe(BuildContext context) =>
    showDialog<FilterRecipe>(
      context: context,
      builder: (context) => const _PasteDialog(),
    );

class _PasteDialog extends StatefulWidget {
  const _PasteDialog();

  @override
  State<_PasteDialog> createState() => _PasteDialogState();
}

class _PasteDialogState extends State<_PasteDialog> {
  final _text = TextEditingController();
  FilterRecipe? _recipe;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final recipe = _recipe;
    return AlertDialog(
      title: Text(l10n.filterPaste),
      content: TextField(
        controller: _text,
        autofocus: true,
        minLines: 2,
        maxLines: 5,
        decoration: InputDecoration(
          hintText: l10n.filterPasteHint,
          errorText: _text.text.trim().isNotEmpty && recipe == null
              ? l10n.filterImportInvalid
              : null,
          helperText: recipe == null
              ? null
              : '${recipe.title}\n'
                    '${l10n.filterRecipeSummary(recipe)}',
          helperMaxLines: 2,
        ),
        onChanged: (t) => setState(() => _recipe = RecipeCodec.parse(t)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          onPressed: recipe == null
              ? null
              : () => Navigator.of(context).pop(recipe),
          child: Text(l10n.filterImport),
        ),
      ],
    );
  }
}

/// Scans a recipe's QR code with the camera, or takes pasted text;
/// `null` when closed.
Future<FilterRecipe?> scanRecipe(BuildContext context) =>
    Navigator.of(context).push<FilterRecipe>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => const _ScanPage(),
      ),
    );

class _ScanPage extends ConsumerStatefulWidget {
  const _ScanPage();

  @override
  ConsumerState<_ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<_ScanPage> {
  // zxing-cpp, bundled: no ML Kit or Play services, and the web build reads
  // codes offline too.
  final _scanner = ScannerController(
    formats: {BarcodeFormat.qrCode},
    scanWindow: const ScanWindow.full(),
  );
  bool _found = false;
  bool _invalid = false;

  /// A photo was picked that holds no QR code.
  bool _noCode = false;

  @override
  void dispose() {
    _scanner.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_found) return;
    for (final code in capture.barcodes) {
      final recipe = RecipeCodec.parse(code.text);
      if (recipe != null) {
        _found = true;
        Navigator.of(context).pop(recipe);
        return;
      }
      if (!_invalid || _noCode) {
        setState(() {
          _invalid = true;
          _noCode = false;
        });
      }
    }
  }

  /// A photo of a code (a screenshot, say) instead of the camera: its code
  /// goes through [_onDetect] like a camera frame.
  Future<void> _photo() async {
    final Uint8List? bytes;
    try {
      bytes = await ref.read(photoPickerProvider).pickFromGallery();
    } on PhotoUnavailable {
      return;
    }
    if (bytes == null || !mounted || _found) return;
    BarcodeCapture? capture;
    try {
      capture = await _scanner.readImage(bytes);
    } on ZxingException {
      capture = null;
    }
    if (!mounted || _found) return;
    if (capture == null) {
      setState(() => _noCode = true);
      return;
    }
    _onDetect(capture);
  }

  /// Pasted text instead of a code: closes the scanner with its recipe.
  Future<void> _paste() async {
    final recipe = await pasteRecipe(context);
    if (recipe == null || !mounted || _found) return;
    _found = true;
    Navigator.of(context).pop(recipe);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: DialInColors.ink,
      appBar: AppBar(title: Text(l10n.filterScan)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          BarcodeScanner(
            controller: _scanner,
            onDetect: _onDetect,
            // Our own hint card and Paste button below are the overlay.
            overlayBuilder: (context, layout) => const SizedBox.shrink(),
            errorBuilder: (context, error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  error.message,
                  textAlign: TextAlign.center,
                  style: text.bodyLarge?.copyWith(color: DialInColors.cream),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ChunkyCard(
                  child: Text(
                    _noCode
                        ? l10n.filterScanNoCode
                        : _invalid
                        ? l10n.filterImportInvalid
                        : l10n.filterScanHint,
                    textAlign: TextAlign.center,
                    style: text.titleMedium,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ChunkyButton(
                        label: l10n.filterPaste,
                        color: DialInColors.latte,
                        expand: true,
                        leading: const Icon(Icons.content_paste_rounded),
                        onPressed: () => unawaited(_paste()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    RoundIconButton(
                      icon: Icons.photo_library_rounded,
                      label: l10n.beanPhotoGallery,
                      size: 52,
                      onPressed: () => unawaited(_photo()),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A shared recipe, ready to brew or keep: opened by an import in the
/// library, or by a shared link.
Future<void> showRecipeImport(BuildContext context, FilterRecipe recipe) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.filterImportTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            RecipePreview(recipe: recipe),
            const SizedBox(height: 16),
            _ImportActions(recipe: recipe),
          ],
        ),
      ),
    );

/// A shared link opened in the app (`/r/<payload>`).
class SharedRecipeScreen extends StatelessWidget {
  const SharedRecipeScreen({required this.payload, super.key});

  final String payload;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final recipe = RecipeCodec.decode(payload);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.filterImportTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (recipe == null) ...[
              Text(
                l10n.filterImportInvalid,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              ChunkyButton(
                label: l10n.actionBack,
                expand: true,
                onPressed: () => context.go(Routes.home),
              ),
            ] else ...[
              RecipePreview(recipe: recipe),
              const SizedBox(height: 16),
              _ImportActions(recipe: recipe),
            ],
          ],
        ),
      ),
    );
  }
}

/// The recipe at a glance: its staircase, the numbers, the preparation
/// and every step.
class RecipePreview extends StatelessWidget {
  const RecipePreview({required this.recipe, super.key});

  final FilterRecipe recipe;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return ChunkyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(recipe.title, style: text.headlineSmall),
          Text(
            '${BrewMethods.label(recipe.method)}, '
            '${l10n.filterRecipeSummary(recipe)}, '
            '${recipe.tempC} °C',
            style: text.bodyMedium,
          ),
          const SizedBox(height: 8),
          PourStaircase(recipe: recipe, height: 120),
          const SizedBox(height: 8),
          if (recipe.prep.isNotEmpty) ...[
            Text(recipe.fill(recipe.prep), style: text.bodyMedium),
            const SizedBox(height: 6),
          ],
          for (var i = 0; i < recipe.steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                recipeStepLine(l10n, recipe, i),
                style: text.bodyMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Keep it in the library, or brew it now with the selected beans.
class _ImportActions extends ConsumerStatefulWidget {
  const _ImportActions({required this.recipe});

  final FilterRecipe recipe;

  @override
  ConsumerState<_ImportActions> createState() => _ImportActionsState();
}

class _ImportActionsState extends ConsumerState<_ImportActions> {
  bool _saved = false;

  // No toast: the check on the button says it is saved.
  Future<void> _save() async {
    await ref.read(recipeRepositoryProvider).save(widget.recipe);
    if (!mounted) return;
    setState(() => _saved = true);
  }

  void _brew() {
    final beanId = ref.read(selectedBeanProvider)?.id;
    ref
        .read(workContextControllerProvider.notifier)
        .selectMethod(
          BrewMethod.filter,
        );
    ref.read(filterControllerProvider(beanId).notifier).use(widget.recipe);
    final navigator = Navigator.of(context);
    final router = GoRouter.of(context);
    if (navigator.canPop()) navigator.pop();
    router.go(Routes.workflow(Workflow.brew));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: ChunkyButton(
            label: l10n.actionSave,
            color: DialInColors.latte,
            expand: true,
            leading: Icon(
              _saved ? Icons.check_rounded : Icons.bookmark_add_outlined,
            ),
            onPressed: _saved ? null : () => unawaited(_save()),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ChunkyButton(
            label: l10n.filterBrewThis,
            expand: true,
            leading: const Icon(Icons.play_arrow_rounded),
            onPressed: _brew,
          ),
        ),
      ],
    );
  }
}
