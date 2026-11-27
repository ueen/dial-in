import 'dart:async';

import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/core/widgets/dial.dart';
import 'package:dial_in/core/widgets/number_stepper.dart';
import 'package:dial_in/core/widgets/pill_toggle.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/data/repositories/repositories.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grind_suggestion.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/grind/widgets/grinder_dial.dart';
import 'package:dial_in/features/grind/widgets/grinder_sheet.dart';
import 'package:dial_in/features/workflow/workflow_scaffold.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Workflow 2 (CLAUDE.md §5.2): the grinder wheel. Needs a bean: without
/// any beans it sends the user to the Beans screen first.
class GrindScreen extends ConsumerWidget {
  const GrindScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final beans = ref.watch(beansProvider);
    final list = beans.value;
    if (list != null && list.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(Routes.beansForGrind);
      });
    }
    // Grind always works on a bean: fall back to the newest one.
    final selected = ref.watch(selectedBeanProvider);
    if (selected == null && list != null && list.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(workContextControllerProvider.notifier)
            .selectBean(list.first.id);
      });
    }
    final bean = selected ?? list?.firstOrNull;
    return WorkflowScaffold(
      workflow: Workflow.grind,
      beanRequired: true,
      body: bean == null
          ? const Center(child: CircularProgressIndicator())
          : _GrindBody(bean: bean),
    );
  }
}

class _GrindBody extends ConsumerStatefulWidget {
  const _GrindBody({required this.bean});

  final Bean bean;

  @override
  ConsumerState<_GrindBody> createState() => _GrindBodyState();
}

class _GrindBodyState extends ConsumerState<_GrindBody> {
  /// Where each grinder's dial is, by grinder id. The database copy is
  /// written a moment after the dial stops moving.
  final _clicks = <int, int>{};
  Timer? _persist;
  ({int grinderId, int clicks})? _pending;

  /// The scale each cached position belongs to: when a grinder's setup is
  /// edited, the repository remaps its position, so the cache is dropped.
  final _scales = <int, GrinderScale>{};

  /// Held from the start: [dispose] flushes the last position, and `ref`
  /// can no longer be used there.
  late final GrinderRepository _grinders;

  @override
  void initState() {
    super.initState();
    _grinders = ref.read(grinderRepositoryProvider);
  }

  @override
  void dispose() {
    _flush();
    super.dispose();
  }

  void _flush() {
    _persist?.cancel();
    final p = _pending;
    _pending = null;
    if (p != null) {
      unawaited(_grinders.setPosition(p.grinderId, p.clicks));
    }
  }

  void _turn(Grinder g, int clicks) {
    final c = g.scale.clamp(clicks);
    if (c == _clicks[g.id]) return;
    setState(() => _clicks[g.id] = c);
    _pending = (grinderId: g.id, clicks: c);
    _persist?.cancel();
    _persist = Timer(const Duration(milliseconds: 400), _flush);
  }

  /// Writes the dial position first, so the edit remaps the latest one.
  void _edit(Grinder g) {
    _flush();
    unawaited(showGrinderSheet(context, grinder: g));
  }

  Future<void> _save(Grinder g, BrewMethod method, int clicks) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    await ref
        .read(grindSettingRepositoryProvider)
        .add(
          beanId: widget.bean.id,
          grinderId: g.id,
          method: method,
          clicks: clicks,
        );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.grindSaved(
              l10n.grind(g.scale, clicks),
              l10n.beanName(widget.bean),
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final grinders = ref.watch(grindersProvider).value;
    final grinder = ref.watch(selectedGrinderProvider);
    final method = ref.watch(workContextControllerProvider).method;
    final controller = ref.read(workContextControllerProvider.notifier);

    final methodToggle = PillToggle<BrewMethod>(
      options: [
        for (final m in BrewMethod.values) PillOption(m, l10n.methodName(m)),
      ],
      selected: method,
      onChanged: controller.selectMethod,
    );

    if (grinders == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (grinder == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          methodToggle,
          const Spacer(),
          const _NoGrinder(),
          const Spacer(),
        ],
      );
    }

    if (_scales[grinder.id] != grinder.scale) {
      _clicks.remove(grinder.id);
      _scales[grinder.id] = grinder.scale;
    }
    final clicks = grinder.scale.clamp(_clicks[grinder.id] ?? grinder.position);
    final history = ref
        .watch(
          grindHistoryProvider(
            beanId: widget.bean.id,
            grinderId: grinder.id,
            method: method,
          ),
        )
        .value;
    final learned = ref
        .watch(grinderHistoryProvider(grinderId: grinder.id, method: method))
        .value;
    final saved = {
      for (final m in BrewMethod.values)
        m: m == method
            ? learned ?? const <GrindSetting>[]
            : ref
                      .watch(
                        grinderHistoryProvider(
                          grinderId: grinder.id,
                          method: m,
                        ),
                      )
                      .value ??
                  const <GrindSetting>[],
    };
    final marks = [
      for (final m in BrewMethod.values)
        for (final s in saved[m]!.take(_maxMarks))
          DialMark(s.clicks, color: methodMarkColor(m), ring: m.index),
    ];
    final beans = ref.watch(beansProvider).value ?? const <Bean>[];
    final suggestion = suggestGrind(
      scale: grinder.scale,
      history: learned ?? const [],
      beanId: widget.bean.id,
      roast: widget.bean.roastLevel,
      roastOf: (id) => beans.where((b) => b.id == id).firstOrNull?.roastLevel,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: methodToggle),
            _GrinderMenu(
              grinders: grinders,
              selected: grinder,
              onSelect: (g) => controller.selectGrinder(g.id),
              onEdit: () => _edit(grinder),
            ),
            const SizedBox(width: 8),
            Tooltip(
              message: l10n.grindEditGrinder,
              child: StepButton(
                icon: Icons.tune_rounded,
                label: l10n.grindEditGrinder,
                onStep: () => _edit(grinder),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _Readout(
          grinder: grinder,
          clicks: clicks,
          onStep: (d) => _turn(grinder, clicks + d),
        ),
        const SizedBox(height: 6),
        _SuggestionPill(
          grinder: grinder,
          suggestion: suggestion,
          onSuggestion: suggestion?.clicks == clicks,
          onApply: suggestion == null
              ? null
              : () => _turn(grinder, suggestion.clicks),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Center(
            child: GrinderDial(
              key: ValueKey(grinder.id),
              grinder: grinder,
              clicks: clicks,
              ghost: suggestion?.clicks,
              marks: marks,
              onChanged: (v) => _turn(grinder, v),
            ),
          ),
        ),
        if (marks.isNotEmpty) ...[
          const SizedBox(height: 6),
          _MarksLegend(grinder: grinder, saved: saved),
        ],
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: ChunkyButton(
                label: l10n.grindSave,
                color: DialInColors.lime,
                leading: const Icon(Icons.bookmark_add_outlined),
                onPressed: () => unawaited(_save(grinder, method, clicks)),
              ),
            ),
            const SizedBox(width: 10),
            _RoundButton(
              icon: Icons.history_rounded,
              label: l10n.grindHistory,
              onPressed: () => unawaited(
                _showHistory(
                  context,
                  grinder: grinder,
                  history: history ?? const [],
                  onPick: (c) => _turn(grinder, c),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Enough dots to show a range without turning the face into noise.
const _maxMarks = 40;

/// What the dots on the dial mean: one entry per method with saved
/// settings, with the range they span in the grinder's notation.
class _MarksLegend extends StatelessWidget {
  const _MarksLegend({required this.grinder, required this.saved});

  final Grinder grinder;
  final Map<BrewMethod, List<GrindSetting>> saved;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = Theme.of(context).textTheme.labelLarge;
    String range(List<GrindSetting> list) {
      final clicks = list.take(_maxMarks).map((s) => s.clicks).toList()..sort();
      final from = l10n.grind(grinder.scale, clicks.first);
      final to = l10n.grind(grinder.scale, clicks.last);
      return from == to ? from : '$from – $to';
    }

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 4,
      children: [
        for (final MapEntry(key: m, value: list) in saved.entries)
          if (list.isNotEmpty)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: methodMarkColor(m),
                    border: Border.all(color: DialInColors.ink, width: 1.5),
                  ),
                ),
                const SizedBox(width: 6),
                Text('${l10n.methodName(m)} ${range(list)}', style: style),
              ],
            ),
      ],
    );
  }
}

class _NoGrinder extends StatelessWidget {
  const _NoGrinder();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return ChunkyCard(
      color: DialInColors.yellow,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ComicIcon(ComicIconKind.dial, size: 96),
          const SizedBox(height: 12),
          Text(l10n.grindNoGrinderTitle, style: text.headlineSmall),
          const SizedBox(height: 6),
          Text(
            l10n.grindNoGrinderBody,
            style: text.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ChunkyButton(
            label: l10n.grindSetUpGrinder,
            color: DialInColors.cream,
            leading: const Icon(Icons.add_rounded),
            onPressed: () => unawaited(showGrinderSheet(context)),
          ),
        ],
      ),
    );
  }
}

/// The big setting with − / + buttons on either side, labelled Finer or
/// Coarser depending on the grinder's direction.
class _Readout extends StatelessWidget {
  const _Readout({
    required this.grinder,
    required this.clicks,
    required this.onStep,
  });

  final Grinder grinder;
  final int clicks;
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scale = grinder.scale;
    final small = Theme.of(context).textTheme.labelSmall;
    // − is always one click down; which way that grinds depends on the dial.
    final lowerIsFiner = scale.finerSign < 0;
    final down = lowerIsFiner ? l10n.grindFiner : l10n.grindCoarser;
    final up = lowerIsFiner ? l10n.grindCoarser : l10n.grindFiner;
    Widget step(IconData icon, String label, VoidCallback? onStep) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StepButton(icon: icon, label: label, size: 52, onStep: onStep),
        const SizedBox(height: 4),
        ExcludeSemantics(child: Text(label, style: small)),
      ],
    );
    return Row(
      children: [
        step(
          Icons.remove_rounded,
          down,
          clicks > scale.minClicks ? () => onStep(-1) : null,
        ),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l10n.grind(scale, clicks),
              style: Theme.of(context).textTheme.displayMedium,
              maxLines: 1,
            ),
          ),
        ),
        step(
          Icons.add_rounded,
          up,
          clicks < scale.maxClicks ? () => onStep(1) : null,
        ),
      ],
    );
  }
}

class _SuggestionPill extends StatelessWidget {
  const _SuggestionPill({
    required this.grinder,
    required this.suggestion,
    required this.onSuggestion,
    required this.onApply,
  });

  final Grinder grinder;

  /// `null` until something was saved on this grinder × method.
  final GrindSuggestion? suggestion;
  final bool onSuggestion;
  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final suggestion = this.suggestion;
    if (suggestion == null) {
      return ChunkySurface(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        radius: 14,
        shadowOffset: const Offset(2, 2),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Row(
          children: [
            const Icon(Icons.auto_awesome_outlined, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.grindLearnTitle, style: text.titleSmall),
                  Text(l10n.grindLearnBody, style: text.bodySmall),
                ],
              ),
            ),
          ],
        ),
      );
    }
    final source = switch (suggestion.source) {
      SuggestionSource.thisBean => l10n.grindSourceThisBean,
      SuggestionSource.otherBeans => l10n.grindSourceOtherBeans(
        suggestion.basedOn,
      ),
    };
    return ChunkySurface(
      color: onSuggestion
          ? DialInColors.lime
          : Theme.of(context).colorScheme.surfaceContainerLowest,
      radius: 14,
      shadowOffset: const Offset(2, 2),
      padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: DialInColors.ink, width: 2),
              color: DialInColors.ink.withValues(alpha: 0.15),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.grindSuggestion(
                    l10n.grind(grinder.scale, suggestion.clicks),
                  ),
                  style: text.titleSmall,
                ),
                Text(source, style: text.bodySmall),
              ],
            ),
          ),
          if (onSuggestion)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Semantics(
                label: l10n.grindOnSuggestion,
                child: const Icon(Icons.check_rounded),
              ),
            )
          else
            TextButton(
              onPressed: onApply,
              child: Text(l10n.grindApplySuggestion),
            ),
        ],
      ),
    );
  }
}

/// Grinder switcher: the current grinder's name; the menu lists the others,
/// "+ Grinder" and "Edit grinder".
class _GrinderMenu extends StatelessWidget {
  const _GrinderMenu({
    required this.grinders,
    required this.selected,
    required this.onSelect,
    required this.onEdit,
  });

  final List<Grinder> grinders;
  final Grinder selected;
  final ValueChanged<Grinder> onSelect;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MenuAnchor(
      alignmentOffset: const Offset(-120, 4),
      menuChildren: [
        for (final g in grinders)
          MenuItemButton(
            leadingIcon: g.id == selected.id
                ? const Icon(Icons.check_rounded)
                : const SizedBox(width: 24),
            onPressed: () => onSelect(g),
            child: Text(g.name),
          ),
        const Divider(),
        MenuItemButton(
          leadingIcon: const Icon(Icons.tune_rounded),
          onPressed: onEdit,
          child: Text(l10n.grindEditGrinder),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.add_rounded),
          onPressed: () => unawaited(showGrinderSheet(context)),
          child: Text(l10n.grindAddGrinder),
        ),
      ],
      builder: (context, menu, _) => Pressable(
        semanticLabel: selected.name,
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
        builder: (context, pressed) => ChunkySurface(
          color: grinderColor(selected),
          radius: double.infinity,
          shadowOffset: const Offset(3, 3),
          pressed: pressed,
          padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
          child: ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: Text(
                    selected.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: DialInFonts.display,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: DialInColors.ink,
                    ),
                  ),
                ),
                const Icon(Icons.expand_more_rounded, color: DialInColors.ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: StepButton(
      icon: icon,
      label: label,
      size: 56,
      onStep: onPressed,
    ),
  );
}

Future<void> _showHistory(
  BuildContext context, {
  required Grinder grinder,
  required List<GrindSetting> history,
  required ValueChanged<int> onPick,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final date = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_Hm();
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Text(l10n.grindHistory, style: text.headlineSmall),
        const SizedBox(height: 8),
        if (history.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(l10n.grindHistoryEmpty, style: text.bodyMedium),
          ),
        for (final s in history)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              l10n.grind(grinder.scale, s.clicks),
              style: text.titleLarge,
            ),
            subtitle: Text(date.format(s.savedAt)),
            trailing: const Icon(Icons.north_west_rounded),
            onTap: () {
              onPick(s.clicks);
              Navigator.of(context).pop();
            },
          ),
      ],
    );
  },
);
