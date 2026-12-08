import 'dart:async';

import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/chunky_tabs.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/core/widgets/pill_toggle.dart';
import 'package:dial_in/core/widgets/selector_bar.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/taste/taste_controller.dart';
import 'package:dial_in/features/taste/widgets/fix_card.dart';
import 'package:dial_in/features/taste/widgets/taste_cards.dart';
import 'package:dial_in/features/taste/widgets/taste_grid.dart';
import 'package:dial_in/features/workflow/workflow_scaffold.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Workflow 4 (CLAUDE.md §7, §16.7): taste it, then fix it. On top, the
/// brew process it fixes (§16.5); then the cheat sheet's grid, the one
/// thing to do, the sour-vs-bitter tip and the rounds so far.
class TasteScreen extends ConsumerStatefulWidget {
  const TasteScreen({super.key});

  @override
  ConsumerState<TasteScreen> createState() => _TasteScreenState();
}

class _TasteScreenState extends ConsumerState<TasteScreen> {
  final GlobalKey _fixKey = GlobalKey();

  /// The note for the next brew, prefilled from the fix.
  final TextEditingController _note = TextEditingController();
  Taste? _noteTaste;
  String _prefill = '';

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  /// Prefills the note with the fix for [taste]. A new taste always
  /// replaces it; the same taste only while the note is untouched (the
  /// grind step changes the suggestion).
  void _syncNote(Taste taste, String prefill) {
    if (taste == _noteTaste && prefill == _prefill) return;
    final replace = taste != _noteTaste || _note.text == _prefill;
    _noteTaste = taste;
    _prefill = prefill;
    if (!replace) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _note.text = prefill;
    });
  }

  void _pick(Taste? taste) {
    ref.read(tasteControllerProvider.notifier).pick(taste);
    if (ref.read(tasteControllerProvider) == null) return;
    // Bring the result card into view once it is laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _fixKey.currentContext;
      if (target == null || !target.mounted) return;
      unawaited(
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final work = ref.watch(tasteContextProvider);
    final taste = ref.watch(tasteControllerProvider);
    final method = work.method;
    final fix = taste == null ? null : TasteFix.of(method, taste);
    final rounds =
        ref
            .watch(tasteHistoryProvider(beanId: work.beanId, method: method))
            .value ??
        const [];
    final grinders = ref.watch(grindersProvider).value ?? const <Grinder>[];
    if (taste != null && fix != null) {
      _syncNote(taste, _notePrefill(l10n, work, fix));
    }

    return WorkflowScaffold(
      workflow: Workflow.taste,
      bottom: fix == null
          ? const SizedBox.shrink()
          : _FixActions(work: work, fix: fix, note: _note),
      // Not lazy: the result card must be built for ensureVisible to reach
      // it below the grid.
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BrewProcessBar(),
            const SizedBox(height: 14),
            if (work.brew == null) ...[
              ChunkyTabs<BrewMethod>(
                options: [
                  for (final m in BrewMethod.values)
                    PillOption(m, l10n.methodName(m)),
                ],
                selected: method,
                onChanged: ref
                    .read(workContextControllerProvider.notifier)
                    .selectMethod,
              ),
              const SizedBox(height: 14),
            ],
            Text(l10n.tasteRule, style: text.titleMedium),
            const SizedBox(height: 12),
            TasteGrid(method: method, selected: taste, onPick: _pick),
            const SizedBox(height: 16),
            Center(
              child: PillToggle<Taste?>(
                options: [PillOption(const Channeling(), l10n.tasteChanneling)],
                selected: taste is Channeling ? taste : null,
                dashed: true,
                onChanged: (_) => _pick(const Channeling()),
              ),
            ),
            if (fix != null) ...[
              const SizedBox(height: 16),
              FixCard(
                key: _fixKey,
                work: work,
                fix: fix,
                onStep: (grinder, clicks) => unawaited(
                  ref
                      .read(tasteControllerProvider.notifier)
                      .setStep(grinder, clicks),
                ),
              ),
              const SizedBox(height: 12),
              _NoteField(controller: _note),
            ],
            const SizedBox(height: 16),
            const TasteHelpCard(),
            if (rounds.isNotEmpty) ...[
              const SizedBox(height: 16),
              TasteHistoryCard(
                rounds: rounds.take(8).toList(),
                method: method,
                grinders: grinders,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The note's first draft: the fix in a line, `2.2 → 2.1` for a grind
/// fix, `32 g → 37 g · 1:2 → 1:2.3` for a yield or ratio fix. A sweet spot
/// leaves nothing to change.
String _notePrefill(AppLocalizations l10n, TasteContext work, TasteFix fix) {
  final action = fix.action;
  final name = l10n.fixActionName(action);
  if (action == FixAction.sweetSpot) return '';
  if (action.changesGrind) {
    final grinder = work.grinder;
    final from = work.ticks;
    final to = work.grindAfter(fix);
    if (grinder == null || from == null || to == null) return name;
    return '$name: ${l10n.grind(grinder.scale, from)} → '
        '${l10n.grind(grinder.scale, to)}';
  }
  final recipe = work.brew?.recipe;
  final after = recipe == null ? null : fix.recipeAfter(recipe);
  if (recipe != null && after != null) {
    return l10n.tasteNoteRecipe(
      name,
      l10n.tenths(recipe.yieldDg),
      l10n.tenths(after.yieldDg),
      l10n.tenths(recipe.ratioX10),
      l10n.tenths(after.ratioX10),
    );
  }
  // Channeling's advice is a paragraph; its name says enough.
  if (action == FixAction.puckPrep || action == FixAction.evenBed) {
    return name;
  }
  return '$name. ${l10n.fixAdvice(action)}';
}

/// The note for the next brew of these beans (or without beans), shown
/// on Brew.
class _NoteField extends StatelessWidget {
  const _NoteField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ChunkyCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: TextField(
        controller: controller,
        minLines: 1,
        maxLines: 4,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: l10n.brewNoteLabel,
          hintText: l10n.brewNoteHint,
          icon: const Icon(Icons.sticky_note_2_outlined),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

/// What to do with the fix: set the grinder and brew again, or save it
/// for next time (the note goes along either way); or save the sweet spot.
class _FixActions extends ConsumerWidget {
  const _FixActions({
    required this.work,
    required this.fix,
    required this.note,
  });

  final TasteContext work;
  final TasteFix fix;
  final TextEditingController note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (fix.action == FixAction.sweetSpot) {
      return ChunkyButton(
        label: l10n.tasteSaveSweetSpot,
        size: ChunkyButtonSize.large,
        expand: true,
        leading: const Icon(Icons.check_rounded),
        onPressed: () => unawaited(_sweetSpot(context, ref)),
      );
    }
    final grind = work.grindAfter(fix) != null;
    return Row(
      children: [
        Expanded(
          child: ChunkyButton(
            label: l10n.tasteSaveForLater,
            color: DialInColors.latte,
            size: ChunkyButtonSize.large,
            expand: true,
            onPressed: () => unawaited(_saveForLater(context, ref)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ChunkyButton(
            label: grind ? l10n.tasteApplyBrew : l10n.tasteBrewAgain,
            size: ChunkyButtonSize.large,
            expand: true,
            onPressed: () => unawaited(_brew(context, ref)),
          ),
        ),
      ],
    );
  }

  /// Sets the grinder (for a grind fix) and goes to Brew.
  Future<void> _brew(BuildContext context, WidgetRef ref) async {
    final router = GoRouter.of(context);
    await ref
        .read(tasteControllerProvider.notifier)
        .apply(work, note: note.text);
    router.go(Routes.workflow(Workflow.brew));
  }

  /// Logs the round and keeps the note; the grinder stays where it is.
  Future<void> _saveForLater(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    await ref
        .read(tasteControllerProvider.notifier)
        .apply(work, setGrinder: false, note: note.text);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.tasteSavedForLater)));
    router.go(Routes.home);
  }

  Future<void> _sweetSpot(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final beans = ref.read(beansProvider).value ?? const <Bean>[];
    final bean = beans.where((b) => b.id == work.beanId).firstOrNull;
    final grinder = work.grinder;
    final ticks = work.ticks;
    await ref
        .read(tasteControllerProvider.notifier)
        .apply(work, note: note.text);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            bean != null && grinder != null && ticks != null
                ? l10n.tasteSweetSpotSaved(
                    l10n.grind(grinder.scale, ticks),
                    l10n.beanName(bean),
                  )
                : l10n.tasteSweetSpotSavedPlain,
          ),
        ),
      );
    router.go(Routes.home);
  }
}

/// The previous brew process, selector-like, with a button to clear it.
/// Without one, it points to Brew.
class BrewProcessBar extends ConsumerWidget {
  const BrewProcessBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final brew = ref.watch(currentBrewProvider).value;
    const icon = ComicIcon(ComicIconKind.cup, size: 40);
    if (brew == null) {
      return SelectorBar(
        leading: icon,
        label: l10n.tasteProcess,
        title: l10n.tasteProcessNone,
        detail: l10n.tasteProcessNoneHint,
        onPressed: () => context.go(Routes.workflow(Workflow.brew)),
        trailing: const Padding(
          padding: EdgeInsets.only(right: 8),
          child: Icon(Icons.chevron_right_rounded, color: DialInColors.ink),
        ),
      );
    }
    final grinders = ref.watch(grindersProvider).value ?? const <Grinder>[];
    final grinder = grinders.where((g) => g.id == brew.grinderId).firstOrNull;
    return SelectorBar(
      leading: icon,
      label: l10n.tasteProcess,
      title: l10n.recipeSummary(brew.recipe),
      detail: _detail(context, brew, grinder),
      color: DialInColors.lime,
      onPressed: () => context.go(Routes.workflow(Workflow.brew)),
      trailing: IconButton(
        tooltip: l10n.tasteProcessClear,
        icon: const Icon(Icons.close_rounded),
        onPressed: () =>
            ref.read(workContextControllerProvider.notifier).selectBrew(null),
      ),
    );
  }

  String? _detail(BuildContext context, Brew brew, Grinder? grinder) {
    final l10n = context.l10n;
    final ticks = brew.grindTicks;
    final time = brew.shotTime;
    final parts = [
      if (grinder != null && ticks != null)
        '${l10n.grind(grinder.scale, ticks)} · ${grinder.name}',
      if (time != null)
        l10n.brewSeconds(
          (time.inMilliseconds / 1000).toStringAsFixed(1),
        ),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}
