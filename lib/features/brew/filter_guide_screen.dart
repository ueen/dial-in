import 'dart:async';

import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/data/services/brew_cues.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/filter_draft.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/brew/espresso_controller.dart';
import 'package:dial_in/features/brew/filter_controller.dart';
import 'package:dial_in/features/brew/widgets/brew_actions.dart';
import 'package:dial_in/features/brew/widgets/pour_staircase.dart';
import 'package:dial_in/features/brew/widgets/pour_step_card.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The filter brew, full screen (CLAUDE.md §6.2): the staircase with its
/// playhead, the big current-step card and the timer. Finish or Fix taste
/// come once the brew is done; until then "Finish / abort" (tap twice)
/// ends it early. Brew sets the recipe up; this screen only guides.
///
/// While the guide runs, a 100 ms ticker repaints and watches for a new
/// step (chime + buzz); the screen stays on. The time itself always comes
/// from the start timestamp, so a late tick never puts the guide behind.
/// Closing keeps the brew (the draft lives on), so it can be resumed.
class FilterGuideScreen extends ConsumerStatefulWidget {
  const FilterGuideScreen({super.key});

  @override
  ConsumerState<FilterGuideScreen> createState() => _FilterGuideScreenState();
}

class _FilterGuideScreenState extends ConsumerState<FilterGuideScreen> {
  late final BrewCues _cues;
  late final FilterControllerProvider _provider;
  Timer? _ticker;
  bool _awake = false;

  /// The step the guide was on at the last tick (−1: not started).
  int _lastIndex = -1;

  @override
  void initState() {
    super.initState();
    _cues = ref.read(brewCuesProvider);
    // The brew belongs to the beans it was set up for, even if the
    // selection changes elsewhere meanwhile.
    _provider = filterControllerProvider(ref.read(selectedBeanProvider)?.id);
    final draft = ref.read(_provider);
    _lastIndex = draft.timer.isIdle
        ? -1
        : draft.recipe == null
        ? -1
        : draft.guide(ref.read(clockProvider)()).index;
    _sync(draft);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    if (_awake) _cues.keepAwake(on: false);
    super.dispose();
  }

  void _sync(FilterDraft draft) {
    final running = draft.timer.isRunning;
    if (draft.timer.isIdle) _lastIndex = -1;
    if (running) {
      _ticker ??= Timer.periodic(const Duration(milliseconds: 100), _tick);
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
    if (running != _awake) {
      _awake = running;
      _cues.keepAwake(on: running);
    }
  }

  void _tick(Timer _) {
    if (!mounted) return;
    final draft = ref.read(_provider);
    if (draft.recipe == null) return;
    final guide = draft.guide(ref.read(clockProvider)());
    if (guide.index != _lastIndex) {
      _lastIndex = guide.index;
      if (guide.isDone) {
        _cues.done();
        // Stops the clock at the finish, so the brew records its time.
        ref.read(_provider.notifier).pause();
      } else if (guide.index >= 0) {
        _cues.step();
      }
    }
    setState(() {});
  }

  void _close() {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(Routes.workflow(Workflow.brew));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ref.listen(_provider, (_, next) => _sync(next));
    final draft = ref.watch(_provider);
    final controller = ref.read(_provider.notifier);
    final recipe = draft.recipe;
    final bean = ref.watch(selectedBeanProvider);
    final close = IconButton(
      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
      icon: const Icon(Icons.close_rounded),
      onPressed: _close,
    );
    if (recipe == null) {
      // Opened without a recipe (a stale link): nothing to guide.
      return Scaffold(
        appBar: AppBar(leading: close),
        body: Center(child: Text(l10n.filterPickRecipe)),
      );
    }
    final guide = draft.guide(ref.watch(clockProvider)());

    return Scaffold(
      appBar: AppBar(
        leading: close,
        title: Text(recipe.title),
        actions: const [_CueModeButton(), SizedBox(width: 4)],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.filterRecipeSummary(recipe),
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  ChunkyCard(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
                    child: PourStaircase(
                      recipe: recipe,
                      height: 170,
                      elapsed: draft.timer.isIdle ? null : guide.elapsed,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: PourStepCard(
                      recipe: recipe,
                      guide: guide,
                      timer: draft.timer,
                      onStart: controller.start,
                      onPause: controller.pause,
                      onReset: controller.reset,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (guide.isDone)
                    BrewActions(bean: bean, method: BrewMethod.filter)
                  else
                    _EndButton(
                      enabled: !draft.timer.isIdle,
                      onEnd: controller.end,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chimes, vibrate or silent at each step: one button that cycles.
class _CueModeButton extends ConsumerWidget {
  const _CueModeButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mode = ref.watch(cueModeSettingProvider);
    final (icon, label) = switch (mode) {
      CueMode.chimes => (
        Icons.notifications_active_rounded,
        l10n.filterCueChimes,
      ),
      CueMode.vibrate => (Icons.vibration_rounded, l10n.filterCueVibrate),
      CueMode.silent => (Icons.notifications_off_rounded, l10n.filterCueSilent),
    };
    return IconButton(
      tooltip: label,
      icon: Icon(icon),
      onPressed: ref.read(cueModeSettingProvider.notifier).next,
    );
  }
}

/// Ends the brew before the guide is through: the first tap asks
/// "Sure?", the second ends it. The question goes away after a few
/// seconds.
class _EndButton extends StatefulWidget {
  const _EndButton({required this.enabled, required this.onEnd});

  final bool enabled;
  final VoidCallback onEnd;

  @override
  State<_EndButton> createState() => _EndButtonState();
}

class _EndButtonState extends State<_EndButton> {
  Timer? _asking;

  @override
  void dispose() {
    _asking?.cancel();
    super.dispose();
  }

  void _tap() {
    if (_asking == null) {
      setState(() {
        _asking = Timer(const Duration(seconds: 4), () {
          if (mounted) setState(() => _asking = null);
        });
      });
      return;
    }
    _asking?.cancel();
    setState(() => _asking = null);
    widget.onEnd();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final asking = _asking != null;
    return ChunkyButton(
      label: asking ? l10n.filterEndSure : l10n.filterEnd,
      color: asking ? DialInColors.orange : DialInColors.latte,
      size: ChunkyButtonSize.large,
      expand: true,
      leading: Icon(asking ? Icons.help_outline_rounded : Icons.stop_rounded),
      onPressed: widget.enabled ? _tap : null,
    );
  }
}
