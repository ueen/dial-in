import 'dart:async';

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/saved_recipe.dart';
import 'package:dial_in/features/brew/filter_controller.dart';
import 'package:dial_in/features/brew/widgets/pour_staircase.dart';
import 'package:dial_in/features/brew/widgets/recipe_editor.dart';
import 'package:dial_in/features/brew/widgets/recipe_import.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Adds a recipe, or edits [saved] (CLAUDE.md §6.2, round 11): the name,
/// the brewer, coffee, water, temperature, the preparation and the steps,
/// each with what to do and how long it takes. A new one can be imported
/// (QR code or pasted text) instead. Nothing is stored until "Save"; a new
/// recipe is then picked for [bean]'s filter brew.
Future<void> showRecipeEditor(
  BuildContext context, {
  SavedRecipe? saved,
  Bean? bean,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) => _EditorSheet(saved: saved, bean: bean),
);

/// A new recipe's starting point: a bloom and one pour.
FilterRecipe _blank() => FilterRecipe(
  doseDg: 150,
  waterG: 250,
  steps: const [
    RecipeStep('Bloom with {2 coffee}g of water', 45, toGrams: 30),
    RecipeStep('Pour up to {water}g', 30, toGrams: 250),
    RecipeStep('Let it drip', 90),
  ],
);

class _EditorSheet extends ConsumerStatefulWidget {
  const _EditorSheet({required this.saved, required this.bean});

  final SavedRecipe? saved;
  final Bean? bean;

  @override
  ConsumerState<_EditorSheet> createState() => _EditorSheetState();
}

class _EditorSheetState extends ConsumerState<_EditorSheet> {
  late FilterRecipe _recipe;
  late final TextEditingController _name;
  late final TextEditingController _prep;

  @override
  void initState() {
    super.initState();
    _recipe = widget.saved?.recipe ?? _blank();
    _name = TextEditingController(text: _recipe.name);
    _prep = TextEditingController(text: _recipe.prep);
  }

  @override
  void dispose() {
    _name.dispose();
    _prep.dispose();
    super.dispose();
  }

  void _set(FilterRecipe recipe) => setState(() => _recipe = recipe);

  /// A scanned or pasted recipe fills the sheet; saving keeps it.
  Future<void> _import() async {
    final recipe = await scanRecipe(context);
    if (recipe == null || !mounted) return;
    _name.text = recipe.name;
    _prep.text = recipe.prep;
    _set(recipe);
  }

  Future<void> _otherMethod() async {
    final typed = await showDialog<String>(
      context: context,
      builder: (context) => _MethodDialog(
        initial: BrewMethods.names.containsKey(_recipe.method)
            ? ''
            : _recipe.method,
      ),
    );
    if (typed == null || typed.trim().isEmpty) return;
    _set(_recipe.copyWith(method: BrewMethods.keyOf(typed)));
  }

  void _moveStep(int from, int to) {
    final steps = [..._recipe.steps];
    final step = steps.removeAt(from);
    steps.insert(to > from ? to - 1 : to, step);
    _set(_recipe.copyWith(steps: steps));
  }

  Future<void> _editStep(int? index) async {
    final result = await showDialog<({RecipeStep? step})>(
      context: context,
      builder: (context) => _StepDialog(
        step: index == null ? null : _recipe.steps[index],
        recipe: _recipe,
      ),
    );
    if (result == null) return;
    final steps = [..._recipe.steps];
    final step = result.step;
    if (index == null) {
      if (step != null) steps.add(step);
    } else if (step == null) {
      steps.removeAt(index);
    } else {
      steps[index] = step;
    }
    _set(_recipe.copyWith(steps: steps));
  }

  Future<void> _save() async {
    final nav = Navigator.of(context);
    final recipe = _recipe.copyWith(name: _name.text, prep: _prep.text);
    final saved = await ref
        .read(recipeRepositoryProvider)
        .save(recipe, id: widget.saved?.id);
    final provider = filterControllerProvider(widget.bean?.id);
    final draft = ref.read(provider);
    // A new recipe is the one to brew; an edited one updates the brew that
    // was picked from it.
    if (widget.saved == null || draft.savedId == saved.id) {
      if (draft.timer.isIdle) ref.read(provider.notifier).select(saved);
    }
    if (nav.mounted) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final r = _recipe;
    final custom = !BrewMethods.names.containsKey(r.method);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.92,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.saved == null
                          ? l10n.filterNew
                          : l10n.filterEditRecipe,
                      style: text.headlineSmall,
                    ),
                  ),
                  if (widget.saved == null)
                    IconButton(
                      tooltip: l10n.filterImport,
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      onPressed: () => unawaited(_import()),
                    ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  TextField(
                    controller: _name,
                    maxLength: FilterRecipe.maxName,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.filterName,
                      hintText: BrewMethods.label(r.method),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.filterMethod, style: text.labelLarge),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final key in BrewMethods.names.keys)
                        ChoiceChip(
                          label: Text(BrewMethods.label(key)),
                          selected: r.method == key,
                          onSelected: (_) => _set(r.copyWith(method: key)),
                        ),
                      if (custom)
                        ChoiceChip(
                          label: Text(r.method),
                          selected: true,
                          onSelected: (_) => unawaited(_otherMethod()),
                        ),
                      ActionChip(
                        avatar: const Icon(Icons.edit_rounded, size: 16),
                        label: Text(l10n.filterOtherMethod),
                        onPressed: () => unawaited(_otherMethod()),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ChunkyCard(
                    padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: RecipeValue(
                            label: l10n.filterCoffeeGrams,
                            format: l10n.tenths,
                            value: r.doseDg,
                            step: 10,
                            min: FilterRecipe.minDoseDg,
                            max: FilterRecipe.maxDoseDg,
                            onChanged: (v) => _set(r.withDose(v)),
                          ),
                        ),
                        Expanded(
                          child: RecipeValue(
                            label: l10n.filterWaterGrams,
                            format: (v) => '$v',
                            value: r.waterG,
                            step: 10,
                            min: FilterRecipe.minWaterG,
                            max: FilterRecipe.maxWaterG,
                            parse: wholeFrom,
                            onChanged: (v) => _set(r.withWater(v)),
                          ),
                        ),
                        Expanded(
                          child: RecipeValue(
                            label: l10n.filterTempC,
                            format: (v) => '$v',
                            value: r.tempC,
                            min: FilterRecipe.minTempC,
                            max: FilterRecipe.maxTempC,
                            parse: wholeFrom,
                            onChanged: (v) => _set(r.copyWith(tempC: v)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _prep,
                    maxLength: FilterRecipe.maxPrep,
                    minLines: 1,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.filterPrep,
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(l10n.filterSteps, style: text.titleMedium),
                  const SizedBox(height: 6),
                  // Drag the handle (or long-press a step) to move it.
                  ReorderableListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    buildDefaultDragHandles: false,
                    proxyDecorator: (child, _, _) => Material(
                      color: DialInColors.cream,
                      shape: RoundedRectangleBorder(
                        side: const BorderSide(
                          color: DialInColors.ink,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: child,
                    ),
                    onReorder: _moveStep,
                    children: [
                      for (var i = 0; i < r.steps.length; i++)
                        ReorderableDelayedDragStartListener(
                          key: ObjectKey(r.steps[i]),
                          index: i,
                          child: _StepRow(
                            recipe: r,
                            index: i,
                            onTap: () => unawaited(_editStep(i)),
                          ),
                        ),
                    ],
                  ),
                  if (r.steps.length < FilterRecipe.maxSteps)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        icon: const Icon(Icons.add_rounded),
                        label: Text(l10n.filterAddStep),
                        onPressed: () => unawaited(_editStep(null)),
                      ),
                    ),
                  Text(
                    l10n.filterAmountHint(
                      '{water}',
                      '{coffee}',
                      '{0.6 water}g',
                    ),
                    style: text.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  ChunkyCard(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
                    child: PourStaircase(recipe: r, height: 110),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: ChunkyButton(
                label: l10n.actionSave,
                size: ChunkyButtonSize.large,
                expand: true,
                leading: const Icon(Icons.check_rounded),
                onPressed: r.steps.isEmpty ? null : () => unawaited(_save()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `250` → 250; whole numbers only.
int? wholeFrom(String text) {
  final v = double.tryParse(text.trim().replaceAll(',', '.'));
  return v == null || v <= 0 ? null : v.round();
}

/// One step in the editor: when it starts, what to do, how long.
class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.recipe,
    required this.index,
    required this.onTap,
  });

  final FilterRecipe recipe;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final s = recipe.steps[index];
    final tabular = text.titleSmall?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 44,
              child: Text(
                clockText(Duration(seconds: recipe.startOf(index))),
                style: tabular,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(recipe.fill(s.text), style: text.bodyLarge),
                  Text(
                    [
                      clockText(Duration(seconds: s.seconds)),
                      if (s.toGrams != null) l10n.filterToGrams(s.toGrams!),
                    ].join(' · '),
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            ReorderableDragStartListener(
              index: index,
              child: Tooltip(
                message: l10n.filterMoveStep,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    Icons.drag_indicator_rounded,
                    color: DialInColors.ink,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A brewer that is not in the list, typed by the user.
class _MethodDialog extends StatefulWidget {
  const _MethodDialog({required this.initial});

  final String initial;

  @override
  State<_MethodDialog> createState() => _MethodDialogState();
}

class _MethodDialogState extends State<_MethodDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    void done() => Navigator.of(context).pop(_text.text);
    return AlertDialog(
      title: Text(l10n.filterMethod),
      content: TextField(
        controller: _text,
        autofocus: true,
        maxLength: FilterRecipe.maxName,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          hintText: l10n.filterMethodHint,
          counterText: '',
        ),
        onSubmitted: (_) => done(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        TextButton(onPressed: done, child: Text(l10n.actionDone)),
      ],
    );
  }
}

/// Edits one step: what to do, how long, and the water after it if it
/// pours. Pops `(step: null)` to delete it.
class _StepDialog extends StatefulWidget {
  const _StepDialog({required this.step, required this.recipe});

  /// `null` = a new step.
  final RecipeStep? step;
  final FilterRecipe recipe;

  @override
  State<_StepDialog> createState() => _StepDialogState();
}

class _StepDialogState extends State<_StepDialog> {
  late final _text = TextEditingController(text: widget.step?.text ?? '');
  late final _seconds = TextEditingController(
    text: '${widget.step?.seconds ?? 30}',
  );
  late final _to = TextEditingController(
    text: widget.step?.toGrams?.toString() ?? '',
  );

  @override
  void dispose() {
    _text.dispose();
    _seconds.dispose();
    _to.dispose();
    super.dispose();
  }

  RecipeStep? get _step {
    final seconds = int.tryParse(_seconds.text.trim());
    if (_text.text.trim().isEmpty || seconds == null || seconds < 1) {
      return null;
    }
    return RecipeStep(
      _text.text.trim(),
      seconds,
      toGrams: int.tryParse(_to.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final step = _step;
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return AlertDialog(
      title: Text(widget.step == null ? l10n.filterAddStep : l10n.filterStep),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _text,
              autofocus: widget.step == null,
              minLines: 1,
              maxLines: 4,
              maxLength: FilterRecipe.maxText,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.filterStepText,
                counterText: '',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _seconds,
                    keyboardType: TextInputType.number,
                    inputFormatters: digits,
                    decoration: InputDecoration(
                      labelText: l10n.filterStepSeconds,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _to,
                    keyboardType: TextInputType.number,
                    inputFormatters: digits,
                    decoration: InputDecoration(
                      labelText: l10n.filterStepToGrams,
                      hintText: l10n.filterStepToHint,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        if (widget.step != null)
          TextButton(
            onPressed: () => Navigator.of(context).pop((step: null)),
            child: Text(l10n.actionDelete),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          onPressed: step == null
              ? null
              : () => Navigator.of(context).pop((step: step)),
          child: Text(l10n.actionDone),
        ),
      ],
    );
  }
}
