import 'dart:async';

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/number_stepper.dart';
import 'package:dial_in/core/widgets/pill_toggle.dart';
import 'package:dial_in/core/widgets/selector_bar.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/features/brew/filter_controller.dart';
import 'package:dial_in/features/brew/widgets/pour_staircase.dart';
import 'package:dial_in/features/brew/widgets/recipe_share_sheet.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Edits the recipe of [bean]'s filter brew (CLAUDE.md §6.2): name,
/// dripper, coffee, ratio and water temperature; the quick builder for
/// bloom + equal pulses; then every step on its own. Nothing changes
/// until "Use" or "Save".
Future<void> showRecipeEditor(BuildContext context, {Bean? bean}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => _EditorSheet(bean: bean),
    );

class _EditorSheet extends ConsumerStatefulWidget {
  const _EditorSheet({required this.bean});

  final Bean? bean;

  @override
  ConsumerState<_EditorSheet> createState() => _EditorSheetState();
}

class _EditorSheetState extends ConsumerState<_EditorSheet> {
  late FilterRecipe _recipe;
  late final TextEditingController _name;
  PulsePlan _plan = const PulsePlan();

  FilterControllerProvider get _provider =>
      filterControllerProvider(widget.bean?.id);

  @override
  void initState() {
    super.initState();
    _recipe = ref.read(_provider).recipe;
    _name = TextEditingController(text: _recipe.name);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _set(FilterRecipe recipe) => setState(() => _recipe = recipe);

  void _build() => _set(
    FilterRecipe.planned(
      doseDg: _recipe.doseDg,
      waterG: _recipe.waterG,
      plan: _plan,
      name: _recipe.name,
      dripper: _recipe.dripper,
      tempC: _recipe.tempC,
    ),
  );

  void _use() {
    ref.read(_provider.notifier).edit(_recipe);
    Navigator.of(context).pop();
  }

  Future<void> _save({bool asNew = false}) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final controller = ref.read(_provider.notifier)..edit(_recipe);
    await controller.saveToLibrary(asNew: asNew);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.filterSavedToLibrary)));
    if (nav.mounted) nav.pop();
  }

  Future<void> _editStep(int index) async {
    final result = await showDialog<({Pour? pour})>(
      context: context,
      builder: (context) =>
          _StepDialog(recipe: _recipe, pour: _recipe.pours[index]),
    );
    if (result == null) return;
    final pours = [..._recipe.pours];
    final pour = result.pour;
    if (pour == null) {
      pours.removeAt(index);
    } else {
      pours[index] = pour;
    }
    _set(_recipe.copyWith(pours: pours));
  }

  void _addStep() {
    final last = _recipe.pours.lastOrNull;
    final at = last == null ? 0 : last.atSeconds + 30;
    _set(
      _recipe.copyWith(
        pours: [
          ..._recipe.pours,
          Pour(atSeconds: at, toGrams: _recipe.waterG),
        ],
        finishSeconds: _recipe.finishSeconds < at + 30
            ? at + 60
            : _recipe.finishSeconds,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final r = _recipe;
    final linked = ref.watch(_provider.select((d) => d.savedId)) != null;
    final lastAt = r.pours.lastOrNull?.atSeconds ?? 0;
    final minFinish = ((lastAt + 5).clamp(FilterRecipe.minFinish, 900) / 5)
        .ceil();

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
                      l10n.filterEditRecipe,
                      style: text.headlineSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.filterShare,
                    icon: const Icon(Icons.ios_share_rounded),
                    onPressed: () => unawaited(showRecipeShare(context, r)),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  ChunkyCard(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
                    child: PourStaircase(recipe: r, height: 120),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _name,
                    maxLength: FilterRecipe.maxName,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.filterName,
                      hintText: l10n.dripperName(r.dripper),
                      counterText: '',
                    ),
                    onChanged: (t) => _set(r.copyWith(name: t)),
                  ),
                  const SizedBox(height: 12),
                  PillToggle<Dripper>(
                    options: [
                      for (final d in Dripper.values)
                        PillOption(d, l10n.dripperName(d)),
                    ],
                    selected: r.dripper,
                    onChanged: (d) => _set(r.copyWith(dripper: d)),
                  ),
                  const SizedBox(height: 16),
                  _Field(
                    label: l10n.filterCoffee,
                    child: NumberStepper(
                      value: r.doseDg ~/ 5,
                      min: FilterRecipe.minDoseDg ~/ 5,
                      max: FilterRecipe.maxDoseDg ~/ 5,
                      format: (v) => l10n.brewGrams(l10n.tenths(v * 5)),
                      semanticLabel: l10n.filterCoffee,
                      onChanged: (v) => _set(r.withDose(v * 5)),
                    ),
                  ),
                  _Field(
                    label: l10n.filterWater,
                    child: waterStepper(
                      l10n,
                      r.waterG,
                      (v) => _set(r.withWater(v)),
                    ),
                  ),
                  _Field(
                    label: l10n.filterTemp,
                    child: NumberStepper(
                      value: r.tempC,
                      min: FilterRecipe.minTempC,
                      format: l10n.filterDegrees,
                      semanticLabel: l10n.filterTemp,
                      onChanged: (v) => _set(r.copyWith(tempC: v)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _BuilderCard(
                    plan: _plan,
                    onChanged: (p) => setState(() => _plan = p),
                    onBuild: _build,
                  ),
                  const SizedBox(height: 20),
                  Text(l10n.filterSteps, style: text.titleMedium),
                  for (var i = 0; i < r.pours.length; i++) ...[
                    const SizedBox(height: 8),
                    _StepRow(recipe: r, index: i, onTap: () => _editStep(i)),
                  ],
                  const SizedBox(height: 10),
                  if (r.pours.length < FilterRecipe.maxPours)
                    ChunkyButton(
                      label: l10n.filterAddStep,
                      color: DialInColors.latte,
                      leading: const Icon(Icons.add_rounded),
                      onPressed: _addStep,
                    ),
                  const SizedBox(height: 12),
                  _Field(
                    label: l10n.filterFinishAt,
                    child: NumberStepper(
                      value: (r.finishSeconds / 5).round(),
                      min: minFinish,
                      max: FilterRecipe.maxFinish ~/ 5,
                      format: (v) => clockText(Duration(seconds: v * 5)),
                      semanticLabel: l10n.filterFinishAt,
                      onChanged: (v) => _set(r.copyWith(finishSeconds: v * 5)),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 2, color: DialInColors.ink),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ChunkyButton(
                          label: l10n.actionSave,
                          color: DialInColors.latte,
                          expand: true,
                          leading: const Icon(Icons.bookmark_add_outlined),
                          onPressed: () => unawaited(_save()),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChunkyButton(
                          label: l10n.filterUse,
                          expand: true,
                          leading: const Icon(Icons.check_rounded),
                          onPressed: _use,
                        ),
                      ),
                    ],
                  ),
                  if (linked)
                    TextButton(
                      onPressed: () => unawaited(_save(asNew: true)),
                      child: Text(l10n.filterSaveCopy),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A label with its stepper on the right.
class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(width: 8),
        // Wide values ("2.5× coffee") shrink rather than overflow on
        // narrow phones or with large text.
        Flexible(
          flex: 3,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: child,
          ),
        ),
      ],
    ),
  );
}

/// Bloom + N equal pulses every M seconds: builds the steps in one go.
class _BuilderCard extends StatelessWidget {
  const _BuilderCard({
    required this.plan,
    required this.onChanged,
    required this.onBuild,
  });

  final PulsePlan plan;
  final ValueChanged<PulsePlan> onChanged;
  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    String seconds(int v) => l10n.filterSecondsValue(v * 5);
    return ChunkyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.filterBuilder, style: text.titleMedium),
          const SizedBox(height: 4),
          _Field(
            label: l10n.filterBloomWater,
            child: NumberStepper(
              value: plan.bloomX10 ~/ 5,
              max: 8,
              format: (v) => l10n.filterTimesDose(l10n.tenths(v * 5)),
              semanticLabel: l10n.filterBloomWater,
              onChanged: (v) => onChanged(plan.copyWith(bloomX10: v * 5)),
            ),
          ),
          if (plan.bloomX10 > 0)
            _Field(
              label: l10n.filterBloomTime,
              child: NumberStepper(
                value: plan.bloomSeconds ~/ 5,
                min: 3,
                max: 18,
                format: seconds,
                semanticLabel: l10n.filterBloomTime,
                onChanged: (v) => onChanged(plan.copyWith(bloomSeconds: v * 5)),
              ),
            ),
          _Field(
            label: l10n.filterPulses,
            child: NumberStepper(
              value: plan.pulses,
              min: PulsePlan.minPulses,
              max: PulsePlan.maxPulses,
              semanticLabel: l10n.filterPulses,
              onChanged: (v) => onChanged(plan.copyWith(pulses: v)),
            ),
          ),
          _Field(
            label: l10n.filterInterval,
            child: NumberStepper(
              value: plan.intervalSeconds ~/ 5,
              min: 2,
              max: 18,
              format: seconds,
              semanticLabel: l10n.filterInterval,
              onChanged: (v) =>
                  onChanged(plan.copyWith(intervalSeconds: v * 5)),
            ),
          ),
          const SizedBox(height: 8),
          ChunkyButton(
            label: l10n.filterBuild,
            expand: true,
            leading: const Icon(Icons.auto_fix_high_rounded),
            onPressed: onBuild,
          ),
        ],
      ),
    );
  }
}

/// One step: its time, what it is, and its note. Tap to edit.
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
    final p = recipe.pours[index];
    final name = l10n.pourName(recipe, index);
    return PickerRow(
      leading: Text(
        clockText(Duration(seconds: p.atSeconds)),
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      title: p.kind.addsWater ? l10n.filterStepTo(name, p.toGrams) : name,
      subtitle: p.note,
      onTap: onTap,
      trailing: const Padding(
        padding: EdgeInsets.only(right: 8),
        child: Icon(Icons.edit_outlined, color: DialInColors.ink),
      ),
    );
  }
}

/// Edits one step; pops `(pour: null)` to delete it.
class _StepDialog extends StatefulWidget {
  const _StepDialog({required this.recipe, required this.pour});

  final FilterRecipe recipe;
  final Pour pour;

  @override
  State<_StepDialog> createState() => _StepDialogState();
}

class _StepDialogState extends State<_StepDialog> {
  late Pour _pour = widget.pour;
  late final _note = TextEditingController(text: widget.pour.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = _pour;
    final nav = Navigator.of(context);
    return AlertDialog(
      title: Text(l10n.filterEditStep),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PillToggle<PourKind>(
            options: [
              for (final k in PourKind.values)
                PillOption(k, l10n.pourKindName(k)),
            ],
            selected: p.kind,
            onChanged: (k) => setState(() => _pour = p.copyWith(kind: k)),
          ),
          const SizedBox(height: 12),
          _Field(
            label: l10n.filterStepAt,
            child: NumberStepper(
              value: (p.atSeconds / 5).round(),
              max: FilterRecipe.maxFinish ~/ 5,
              format: (v) => clockText(Duration(seconds: v * 5)),
              semanticLabel: l10n.filterStepAt,
              onChanged: (v) =>
                  setState(() => _pour = p.copyWith(atSeconds: v * 5)),
            ),
          ),
          if (p.kind.addsWater)
            _Field(
              label: l10n.filterWaterTo,
              child: NumberStepper(
                value: p.toGrams.clamp(0, widget.recipe.waterG),
                max: widget.recipe.waterG,
                format: (v) => l10n.brewGrams('$v'),
                semanticLabel: l10n.filterWaterTo,
                onChanged: (v) =>
                    setState(() => _pour = p.copyWith(toGrams: v)),
              ),
            ),
          const SizedBox(height: 8),
          TextField(
            controller: _note,
            maxLength: FilterRecipe.maxNote,
            decoration: InputDecoration(
              labelText: l10n.filterNote,
              counterText: '',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => nav.pop((pour: null)),
          child: Text(l10n.actionDelete),
        ),
        TextButton(
          onPressed: nav.pop,
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          onPressed: () {
            final note = _note.text.trim();
            nav.pop((
              pour: note.isEmpty
                  ? p.withoutNote()
                  : p.copyWith(
                      note: note,
                    ),
            ));
          },
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}

/// The recipe's water in 5 g steps; an odd amount (an import) snaps to
/// the next step.
NumberStepper waterStepper(
  AppLocalizations l10n,
  int waterG,
  ValueChanged<int> onWater,
) => NumberStepper(
  value: waterG ~/ 5,
  min: FilterRecipe.minWaterG ~/ 5,
  max: FilterRecipe.maxWaterG ~/ 5,
  format: (v) => l10n.brewGrams('${v * 5}'),
  semanticLabel: l10n.filterWater,
  onChanged: (v) => onWater(v * 5),
);
