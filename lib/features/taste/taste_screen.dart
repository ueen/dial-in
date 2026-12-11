import 'dart:async';

import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/core/widgets/pill_toggle.dart';
import 'package:dial_in/core/widgets/round_icon_button.dart';
import 'package:dial_in/core/widgets/selector_bar.dart';
import 'package:dial_in/core/widgets/title_tabs.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/data/repositories/repositories.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_draft.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/brew/espresso_controller.dart';
import 'package:dial_in/features/brew/widgets/brew_history.dart';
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

  /// The note for the next brew, prefilled from the fix. It is only
  /// saved when asked to (its button) or once it is edited (§21.6).
  final TextEditingController _note = TextEditingController();
  Taste? _noteTaste;
  String _prefill = '';

  /// What this screen last saved as the note (`null`: nothing yet).
  String? _savedNote;
  Timer? _noteEdit;

  /// Held from the start: [dispose] saves a pending edit, and `ref` can no
  /// longer be used there.
  late final BrewNoteRepository _notes;
  late TasteContext _work;

  /// The taste and brew the fix card shows; a new one resets it.
  (Taste?, int?)? _cardKey;

  /// Whether the dose alternative is shown instead of the cell's fix, and
  /// the next shot as edited.
  bool _alt = false;
  EspressoDraft? _shot;

  @override
  void initState() {
    super.initState();
    _notes = ref.read(brewNoteRepositoryProvider);
    _note.addListener(_onNoteText);
  }

  @override
  void dispose() {
    if (_noteEdit?.isActive ?? false) unawaited(_saveNote());
    _noteEdit?.cancel();
    _note.dispose();
    super.dispose();
  }

  /// Redraws the save button when the text changes.
  void _onNoteText() => setState(() {});

  /// The user typed: save a moment after they stop.
  void _onNoteEdited(String _) {
    _noteEdit?.cancel();
    _noteEdit = Timer(const Duration(milliseconds: 600), _saveNote);
  }

  Future<void> _saveNote() async {
    _noteEdit?.cancel();
    final text = _note.text.trim();
    if (mounted) setState(() => _savedNote = _note.text);
    await _notes.write(beanId: _work.beanId, method: _work.method, note: text);
  }

  /// Saves an edit that is still waiting, before leaving the screen.
  Future<void> _flushNote() async {
    if (_noteEdit?.isActive ?? false) await _saveNote();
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
    final work = _work = ref.watch(tasteContextProvider);
    final taste = ref.watch(tasteControllerProvider);
    final method = work.method;
    final fix = taste == null ? null : work.fixFor(taste);
    final bean = work.beanId == null
        ? null
        : (ref.watch(beansProvider).value ?? const <Bean>[])
              .where((b) => b.id == work.beanId)
              .firstOrNull;
    // A new taste or brew starts from the fix itself.
    final key = (taste, work.brew?.id);
    if (key != _cardKey) {
      _cardKey = key;
      _alt = false;
      _shot = null;
    }
    final alternative = fix?.alternative;
    // The fix shown: the cell's, or its dose alternative.
    final shown = _alt && alternative != null ? alternative : fix;
    final shot = _shot ?? _nextShot(work, shown);
    if (taste != null && shown != null) {
      _syncNote(taste, _notePrefill(l10n, work, shown, shot: shot));
    }

    return WorkflowScaffold(
      workflow: Workflow.taste,
      bottom: shown == null
          ? const SizedBox.shrink()
          : _FixActions(
              work: work,
              fix: shown,
              shot: shot?.recipe,
              beforeLeave: _flushNote,
            ),
      // Not lazy: the result card must be built for ensureVisible to reach
      // it below the grid.
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BrewProcessBar(),
            const SizedBox(height: 14),
            if (work.brew == null)
              TitleTabs<BrewMethod>(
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
            TasteGrid(
              method: method,
              turbo: work.turbo,
              selected: taste,
              onPick: _pick,
            ),
            const SizedBox(height: 16),
            Center(
              child: PillToggle<Taste?>(
                options: [PillOption(const Channeling(), l10n.tasteChanneling)],
                selected: taste is Channeling ? taste : null,
                dashed: true,
                onChanged: (_) => _pick(const Channeling()),
              ),
            ),
            if (fix != null && shown != null) ...[
              const SizedBox(height: 16),
              FixCard(
                key: _fixKey,
                work: work,
                fix: shown,
                bean: bean,
                taste: taste,
                other: alternative == null
                    ? null
                    : shown == fix
                    ? alternative
                    : fix,
                onOther: () => setState(() {
                  _alt = !_alt;
                  _shot = null;
                }),
                shot: shot,
                onShot: (d) => setState(() => _shot = d),
                note: _NoteField(
                  controller: _note,
                  saved: _savedNote != null && _savedNote == _note.text,
                  onEdited: _onNoteEdited,
                  onSave: _note.text.trim().isEmpty && _savedNote == null
                      ? null
                      : () => unawaited(_saveNote()),
                ),
              ),
            ],
            const SizedBox(height: 16),
            const TasteHelpCard(),
          ],
        ),
      ),
    );
  }
}

/// The note's first draft: the fix in a line, `2.2 → 2.1` for a grind
/// fix, `1:2 → 1:2.3` for a yield or ratio fix, `16 → 15 g` for less dose.
/// A sweet spot leaves nothing to change.
String _notePrefill(
  AppLocalizations l10n,
  TasteContext work,
  TasteFix fix, {
  required EspressoDraft? shot,
}) {
  final action = fix.action;
  final name = l10n.fixActionName(action);
  if (action.doseSign != 0) {
    final from = work.brew?.espresso;
    final to = shot?.recipe;
    if (from == null || to == null) return name;
    return '$name: ${l10n.tenths(from.doseDg)} → ${l10n.tenths(to.doseDg)} g';
  }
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
  final after =
      shot?.recipe.ratioX10 ??
      (recipe == null ? null : fix.recipeAfter(recipe)?.ratioX10);
  if (recipe != null && after != null) {
    return l10n.tasteNoteRecipe(
      name,
      l10n.tenths(recipe.ratioX10),
      l10n.tenths(after),
    );
  }
  // Channeling's advice is a paragraph; its name says enough.
  if (action == FixAction.puckPrep || action == FixAction.evenBed) {
    return name;
  }
  return '$name. ${l10n.fixAdvice(action)}';
}

/// The next espresso shot [fix] suggests: the tasted one with the yield a
/// yield fix asks for, or with a dose fix's dose. `null` for filter and
/// for fixes that keep the recipe.
EspressoDraft? _nextShot(TasteContext work, TasteFix? fix) {
  final from = work.brew?.espresso;
  if (from == null || fix == null) return null;
  final dosed = fix.doseAfter(from);
  if (dosed != null) return EspressoDraft(recipe: dosed);
  final after = fix.recipeAfter(from);
  if (after == null) return null;
  return EspressoDraft(recipe: from.withYield(after.yieldDg));
}

class _NoteField extends StatelessWidget {
  const _NoteField({
    required this.controller,
    required this.saved,
    required this.onEdited,
    required this.onSave,
  });

  final TextEditingController controller;
  final bool saved;
  final ValueChanged<String> onEdited;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onEdited,
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.brewNoteLabel,
              hintText: l10n.brewNoteHint,
              icon: const Icon(Icons.sticky_note_2_outlined),
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
        const SizedBox(width: 8),
        RoundIconButton(
          icon: saved ? Icons.check_rounded : Icons.bookmark_add_outlined,
          label: saved ? l10n.tasteNoteSaved : l10n.tasteNoteSave,
          color: saved ? null : DialInColors.yellow,
          // Saved: the check only says so.
          onPressed: saved ? () {} : onSave,
        ),
      ],
    );
  }
}

/// What to do with the fix: set the grinder and brew again, or save it
/// for next time; or save the sweet spot. The note saves on its own.
class _FixActions extends ConsumerWidget {
  const _FixActions({
    required this.work,
    required this.fix,
    required this.beforeLeave,
    this.shot,
  });

  final TasteContext work;
  final TasteFix fix;

  /// The next espresso shot, kept for the bean when brewing again.
  final EspressoRecipe? shot;

  /// Saves a note edit that is still waiting.
  final Future<void> Function() beforeLeave;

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
    await beforeLeave();
    final shot = this.shot;
    if (shot != null) {
      await ref
          .read(espressoControllerProvider(work.beanId).notifier)
          .plan(shot);
    }
    await ref.read(tasteControllerProvider.notifier).apply(work, fix: fix);
    router.go(Routes.workflow(Workflow.brew));
  }

  /// Logs the round and keeps the note; the grinder stays where it is.
  Future<void> _saveForLater(BuildContext context, WidgetRef ref) async {
    final router = GoRouter.of(context);
    await beforeLeave();
    await ref
        .read(tasteControllerProvider.notifier)
        .apply(work, fix: fix, setGrinder: false);
    router.go(Routes.home);
  }

  Future<void> _sweetSpot(BuildContext context, WidgetRef ref) async {
    final router = GoRouter.of(context);
    await beforeLeave();
    await ref.read(tasteControllerProvider.notifier).apply(work, fix: fix);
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
      // Which brew to fix: the last brews of this bean × method.
      onPressed: () => unawaited(
        showBrewHistory(
          context,
          beanId: brew.beanId,
          method: brew.method,
          currentId: brew.id,
          onPick: (b) =>
              ref.read(workContextControllerProvider.notifier).selectBrew(b.id),
        ),
      ),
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
