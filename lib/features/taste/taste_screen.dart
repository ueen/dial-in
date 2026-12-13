import 'dart:async';

import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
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
import 'package:dial_in/domain/brew/filter_draft.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/beans/widgets/bean_bar.dart';
import 'package:dial_in/features/brew/espresso_controller.dart';
import 'package:dial_in/features/brew/filter_controller.dart';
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

  /// The next filter cup as edited (a ratio or dose fix).
  FilterDraft? _cup;

  /// Whether the sour-or-bitter tip is open.
  bool _help = false;
  final GlobalKey _helpKey = GlobalKey();

  /// Opens or closes the tip on its own (nothing to do with Channeling).
  void _toggleHelp() => setState(() => _help = !_help);

  /// Once the tip has grown it is scrolled fully into view: it opens near
  /// the bottom of the screen.
  void _showHelp() {
    // onEnd comes on the last tick, before that frame's layout.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _helpKey.currentContext;
      if (!mounted || !_help || context == null) return;
      unawaited(
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ),
      );
    });
  }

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
          // It sits below the grid: scroll until its end shows.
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
      _cup = null;
    }
    final alternative = fix?.alternative;
    // The fix shown: the cell's, or its dose alternative.
    final shown = _alt && alternative != null ? alternative : fix;
    final shot = _shot ?? _nextShot(work, shown);
    final filterLinked = ref.watch(
      filterControllerProvider(work.beanId).select((d) => d.linked),
    );
    final cup = _cup ?? _nextCup(work, shown, linked: filterLinked);
    final card = fix == null || shown == null
        ? null
        : FixCard(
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
              _cup = null;
            }),
            shot: shot,
            onShot: (d) => setState(() => _shot = d),
            cup: cup,
            onCup: (d) => setState(() => _cup = d),
            note: _NoteField(
              controller: _note,
              saved: _savedNote != null && _savedNote == _note.text,
              onEdited: _onNoteEdited,
              onSave: _note.text.trim().isEmpty && _savedNote == null
                  ? null
                  : () => unawaited(_saveNote()),
            ),
          );
    if (taste != null && shown != null) {
      _syncNote(
        taste,
        _notePrefill(l10n, work, shown, shot: shot, cup: cup?.recipe),
      );
    }

    return WorkflowScaffold(
      workflow: Workflow.taste,
      // The bean bar scrolls away with the grid.
      showBeanBar: false,
      bottom: shown == null
          ? const SizedBox.shrink()
          : _FixActions(
              work: work,
              fix: shown,
              shot: shot?.recipe,
              cup: cup?.recipe,
              beforeLeave: _flushNote,
            ),
      // Not lazy: the result card must be built for ensureVisible to reach
      // it below the grid.
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BeanBar(),
            const SizedBox(height: 12),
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
            // The pill centred, the "?" apart at the edge: two controls.
            Row(
              children: [
                const SizedBox(width: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Center(
                    child: PillToggle<Taste?>(
                      options: [
                        PillOption(const Channeling(), l10n.tasteChanneling),
                      ],
                      selected: taste is Channeling ? taste : null,
                      dashed: true,
                      onChanged: (_) => _pick(const Channeling()),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _HelpButton(open: _help, onPressed: _toggleHelp),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              onEnd: _showHelp,
              child: _help
                  ? Padding(
                      key: _helpKey,
                      padding: const EdgeInsets.only(top: 16),
                      child: const TasteHelpCard(),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            // The fix under the grid's legend and the Channeling pill.
            if (card != null) ...[
              const SizedBox(height: 16),
              card,
            ],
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
  FilterRecipe? cup,
}) {
  final action = fix.action;
  final name = l10n.fixActionName(action);
  if (action.doseSign != 0) {
    final from = work.brew?.recipe;
    final to = shot?.recipe ?? cup;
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
      cup?.ratioX10 ??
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

/// The next filter cup [fix] suggests, as Brew's recipe card holds it: the
/// tasted recipe with the water a ratio fix asks for, or a gram more or
/// less coffee at the same ratio. `null` for espresso and other fixes.
FilterDraft? _nextCup(
  TasteContext work,
  TasteFix? fix, {
  required bool linked,
}) {
  final from = work.brew?.filter;
  if (from == null || fix == null) return null;
  final sign = fix.action.doseSign;
  if (sign != 0) {
    final recipe = from.scaledTo(from.doseDg + sign * TasteFix.doseStepDg);
    return FilterDraft(recipe: recipe, linked: linked);
  }
  final after = fix.recipeAfter(from);
  if (after == null) return null;
  return FilterDraft(
    recipe: from.withWater(after.yieldDg ~/ 10),
    linked: linked,
  );
}

/// The "?" by the Channeling pill: opens how to tell sour from bitter.
/// Sour lime on the bitter grey.
class _HelpButton extends StatelessWidget {
  const _HelpButton({required this.open, required this.onPressed});

  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    expanded: open,
    child: RoundIconButton(
      icon: Icons.help_outline_rounded,
      label: context.l10n.tasteHelpTitle,
      color: DialInColors.bitter,
      size: 40,
      onPressed: onPressed,
      symbol: const Text(
        '?',
        style: TextStyle(
          fontFamily: DialInFonts.display,
          fontWeight: FontWeight.w800,
          fontSize: 24,
          height: 1,
          color: DialInColors.lime,
        ),
      ),
    ),
  );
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
            style: Theme.of(context).textTheme.bodyMedium,
            decoration: InputDecoration(
              hintText: l10n.brewNoteHint,
              prefixIcon: const Icon(Icons.sticky_note_2_outlined, size: 20),
              prefixIconConstraints: const BoxConstraints(minWidth: 30),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 6),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
            ),
          ),
        ),
        const SizedBox(width: 6),
        RoundIconButton(
          size: 36,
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
    this.cup,
  });

  final TasteContext work;
  final TasteFix fix;

  /// The next filter cup, kept for the bean and recipe when brewing again.
  final FilterRecipe? cup;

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
    final cup = this.cup;
    if (cup != null) {
      final filter = filterControllerProvider(work.beanId);
      await ref
          .read(filter.notifier)
          .plan(cup, linked: ref.read(filter).linked);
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
/// Tapping it, empty or not, opens the last brews to pick one to fix.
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
        // No brew this session: pick one from this bean × method's last.
        onPressed: () {
          final work = ref.read(workContextControllerProvider);
          unawaited(
            showBrewHistory(
              context,
              beanId: work.beanId,
              method: work.method,
              onPick: (b) => ref
                  .read(workContextControllerProvider.notifier)
                  .selectBrew(b.id),
            ),
          );
        },
        trailing: const Padding(
          padding: EdgeInsets.only(right: 8),
          child: Icon(Icons.expand_more_rounded, color: DialInColors.ink),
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
        l10n.grindOn(l10n.grind(grinder.scale, ticks), grinder.name),
      if (time != null)
        l10n.brewSeconds(
          (time.inMilliseconds / 1000).toStringAsFixed(1),
        ),
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }
}
