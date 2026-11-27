import 'dart:async';

import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/number_stepper.dart';
import 'package:dial_in/core/widgets/pill_toggle.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_presets.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/features/grind/widgets/grinder_dial.dart';
import 'package:dial_in/features/grind/widgets/grinder_ruler.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Add or edit a grinder (CLAUDE.md §5.1, §12.2): how its dial is numbered,
/// shown live as a ruler and as a dial to try.
class GrinderSetupScreen extends ConsumerStatefulWidget {
  const GrinderSetupScreen({this.grinderId, super.key});

  /// `null` for a new grinder.
  final int? grinderId;

  @override
  ConsumerState<GrinderSetupScreen> createState() => _GrinderSetupState();
}

class _GrinderSetupState extends ConsumerState<GrinderSetupScreen> {
  static const capColors = [
    0xFFFFD25E, // yellow
    0xFFC8E35A, // lime
    0xFFFF7A1A, // orange
    0xFFD6A56A, // latte
    0xFFC9C5BE, // metal
    0xFF5D6B56, // bitter green
  ];

  final _name = TextEditingController();
  Grinder? _draft;
  int _preview = 0;
  bool _missing = false;

  bool get _isNew => widget.grinderId == null;

  @override
  void initState() {
    super.initState();
    final id = widget.grinderId;
    if (id == null) {
      _draft = Grinder(
        id: Grinder.unsaved,
        name: '',
        scale: GrinderPreset.handMultiTurn.scale,
      );
    } else {
      unawaited(_load(id));
    }
  }

  Future<void> _load(int id) async {
    final g = await ref.read(grinderRepositoryProvider).byId(id);
    if (!mounted) return;
    setState(() {
      _missing = g == null;
      _draft = g;
      _preview = g?.position ?? 0;
      _name.text = g?.name ?? '';
    });
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _update(Grinder Function(Grinder g) change) => setState(() {
    final next = change(_draft!).fitToScale();
    _draft = next;
    _preview = next.scale.clamp(_preview);
  });

  void _scale(GrinderScale Function(GrinderScale s) change) =>
      _update((g) => g.copyWith(scale: change(g.scale)));

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _name.text.trim();
    final g = _draft!.copyWith(
      name: name.isEmpty ? l10n.grinderDefaultName : name,
      position: _isNew ? _preview : null,
    );
    final saved = await ref.read(grinderRepositoryProvider).save(g);
    if (_isNew) {
      ref.read(workContextControllerProvider.notifier).selectGrinder(saved.id);
    }
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final g = _draft!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.grinderDeleteTitle(g.name)),
        content: Text(l10n.grinderDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          ChunkyButton(
            label: l10n.actionDelete,
            color: DialInColors.orange,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(grinderRepositoryProvider).delete(g.id);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final g = _draft;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.pop()),
        title: Text(_isNew ? l10n.grinderNewTitle : l10n.grinderEditTitle),
        actions: [
          if (!_isNew && g != null)
            IconButton(
              tooltip: l10n.actionDelete,
              onPressed: () => unawaited(_delete()),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: g == null
            ? Center(
                child: _missing
                    ? const Icon(Icons.error_outline)
                    : const CircularProgressIndicator(),
              )
            : Column(
                children: [
                  Expanded(child: _form(context, g)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 528),
                      child: ChunkyButton(
                        label: context.l10n.actionSave,
                        color: DialInColors.lime,
                        size: ChunkyButtonSize.large,
                        expand: true,
                        onPressed: () => unawaited(_save()),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _form(BuildContext context, Grinder g) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final s = g.scale;
    const gap = SizedBox(height: 16);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.grinderName,
                hintText: l10n.grinderNameHint,
              ),
            ),
            gap,
            PillToggle<GrinderType>(
              options: [
                for (final t in GrinderType.values)
                  PillOption(t, l10n.grinderTypeName(t)),
              ],
              selected: g.type,
              onChanged: (t) => _update((g) => g.copyWith(type: t)),
            ),
            if (_isNew) ...[
              gap,
              Text(l10n.grinderPresets, style: text.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in GrinderPreset.values)
                    _PresetChip(
                      label: l10n.presetName(p),
                      selected: p.scale == s && p.type == g.type,
                      onTap: () => _update(
                        (g) => g.copyWith(scale: p.scale, type: p.type),
                      ),
                    ),
                ],
              ),
            ],
            gap,
            ChunkyCard(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.grinderNumbers, style: text.titleMedium),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _Labeled(
                          label: l10n.grinderFrom,
                          child: NumberStepper(
                            value: s.firstNumber,
                            max: s.lastNumber,
                            semanticLabel: l10n.grinderFrom,
                            onChanged: (v) =>
                                _scale((s) => s.copyWith(firstNumber: v)),
                          ),
                        ),
                      ),
                      Expanded(
                        child: _Labeled(
                          label: l10n.grinderTo,
                          child: NumberStepper(
                            value: s.lastNumber,
                            min: s.firstNumber,
                            semanticLabel: l10n.grinderTo,
                            onChanged: (v) =>
                                _scale((s) => s.copyWith(lastNumber: v)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _StepperRow(
                    label: l10n.grinderSteps,
                    value: s.stepsPerNumber,
                    min: 1,
                    max: GrinderScale.maxStepsPerNumber,
                    onChanged: (v) =>
                        _scale((s) => s.copyWith(stepsPerNumber: v)),
                  ),
                  const SizedBox(height: 12),
                  _StepperRow(
                    label: l10n.grinderTurns,
                    value: s.maxTurns,
                    min: 1,
                    max: GrinderScale.maxTurnsLimit,
                    onChanged: (v) => _scale((s) => s.copyWith(maxTurns: v)),
                  ),
                  const SizedBox(height: 4),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.grinderNegative, style: text.titleSmall),
                    subtitle: Text(l10n.grinderNegativeHint),
                    value: s.allowNegative,
                    onChanged: (v) =>
                        _scale((s) => s.copyWith(allowNegative: v)),
                  ),
                ],
              ),
            ),
            gap,
            Text(l10n.grinderScaleTitle, style: text.titleMedium),
            const SizedBox(height: 6),
            ChunkySurface(
              color: Theme.of(context).colorScheme.surfaceContainerLowest,
              radius: 14,
              shadowOffset: const Offset(2, 2),
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: GrinderRuler(scale: s, highlight: _preview),
            ),
            const SizedBox(height: 6),
            Text(
              [
                l10n.grinderScaleRange(
                  l10n.grind(s, s.minClicks),
                  l10n.grind(s, s.maxClicks),
                ),
                l10n.grinderScalePerTurn(s.clicksPerTurn),
              ].join('  ·  '),
              style: text.bodySmall,
            ),
            gap,
            Text(l10n.grinderPreview, style: text.titleMedium),
            const SizedBox(height: 4),
            Center(
              child: Text(
                l10n.grind(s, _preview),
                style: text.displaySmall,
              ),
            ),
            SizedBox(
              height: 280,
              child: Center(
                child: GrinderDial(
                  grinder: g,
                  clicks: _preview,
                  ghost: g.espressoHint ?? g.filterHint,
                  onChanged: (v) => setState(() => _preview = v),
                ),
              ),
            ),
            gap,
            Text(l10n.grinderHintsTitle, style: text.titleMedium),
            const SizedBox(height: 2),
            Text(l10n.grinderHintsBody, style: text.bodySmall),
            const SizedBox(height: 8),
            for (final m in BrewMethod.values) ...[
              _HintRow(
                label: l10n.grinderHintSet(l10n.methodName(m)),
                value: g.hintFor(m) == null
                    ? null
                    : l10n.grind(s, g.hintFor(m)!),
                onSet: () => _update(
                  (g) => switch (m) {
                    BrewMethod.espresso => g.copyWith(
                      espressoHint: () => _preview,
                    ),
                    BrewMethod.filter => g.copyWith(filterHint: () => _preview),
                  },
                ),
                onClear: () => _update(
                  (g) => switch (m) {
                    BrewMethod.espresso => g.copyWith(espressoHint: () => null),
                    BrewMethod.filter => g.copyWith(filterHint: () => null),
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
            gap,
            Text(l10n.grinderCapColor, style: text.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in capColors)
                  _Swatch(
                    color: Color(c),
                    selected: g.capColor == c,
                    onTap: () => _update((g) => g.copyWith(capColor: c)),
                  ),
              ],
            ),
            gap,
            _StepperRow(
              label: l10n.grinderFixStep,
              hint: l10n.grinderFixStepHint,
              value: g.fixStepClicks,
              min: 1,
              max: 10,
              onChanged: (v) => _update((g) => g.copyWith(fixStepClicks: v)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ExcludeSemantics(
        child: Text(label, style: Theme.of(context).textTheme.labelMedium),
      ),
      const SizedBox(height: 4),
      child,
    ],
  );
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.hint,
  });

  final String label;
  final String? hint;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.titleSmall),
                if (hint != null) Text(hint!, style: text.bodySmall),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        NumberStepper(
          value: value,
          min: min,
          max: max,
          semanticLabel: label,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _HintRow extends StatelessWidget {
  const _HintRow({
    required this.label,
    required this.value,
    required this.onSet,
    required this.onClear,
  });

  final String label;
  final String? value;
  final VoidCallback onSet;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: ChunkyButton(
          label: label,
          color: value == null ? DialInColors.cream : DialInColors.yellow,
          leading: const Icon(Icons.push_pin_outlined),
          onPressed: onSet,
        ),
      ),
      if (value != null) ...[
        const SizedBox(width: 10),
        InputChip(
          label: Text(value!),
          onDeleted: onClear,
          deleteButtonTooltipMessage: MaterialLocalizations.of(
            context,
          ).deleteButtonTooltip,
        ),
      ],
    ],
  );
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onTap,
    selected: selected,
    semanticLabel: label,
    builder: (context, pressed) => ChunkySurface(
      color: selected
          ? DialInColors.lime
          : Theme.of(context).colorScheme.surfaceContainerLowest,
      radius: double.infinity,
      shadowOffset: selected ? const Offset(1, 1) : const Offset(2, 2),
      pressed: pressed,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: ExcludeSemantics(
        child: Text(label, style: Theme.of(context).textTheme.labelLarge),
      ),
    ),
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onTap,
    selected: selected,
    semanticLabel: context.l10n.grinderCapColor,
    builder: (context, pressed) => SizedBox.square(
      dimension: 44,
      child: ChunkySurface(
        color: color,
        radius: double.infinity,
        shadowOffset: selected ? const Offset(1, 1) : const Offset(3, 3),
        pressed: pressed,
        child: selected ? const Center(child: Icon(Icons.check_rounded)) : null,
      ),
    ),
  );
}
