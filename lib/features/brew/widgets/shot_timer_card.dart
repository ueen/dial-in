import 'dart:async';

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/number_stepper.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/brew/shot_timer.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// The optional shot timer (CLAUDE.md §6.1). The time comes from the start
/// timestamp, so it stays right in the background; the card only repaints
/// while it runs.
class ShotTimerCard extends StatefulWidget {
  const ShotTimerCard({
    required this.timer,
    required this.target,
    required this.now,
    required this.onStart,
    required this.onStop,
    required this.onReset,
    super.key,
  });

  final ShotTimer timer;

  /// Target time, a guide only.
  final IntRange target;
  final DateTime Function() now;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final VoidCallback onReset;

  @override
  State<ShotTimerCard> createState() => _ShotTimerCardState();
}

class _ShotTimerCardState extends State<ShotTimerCard> {
  Timer? _repaint;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(ShotTimerCard old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _repaint?.cancel();
    super.dispose();
  }

  void _sync() {
    if (widget.timer.isRunning) {
      _repaint ??= Timer.periodic(
        const Duration(milliseconds: 100),
        (_) => setState(() {}),
      );
    } else {
      _repaint?.cancel();
      _repaint = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final timer = widget.timer;
    final elapsed = timer.elapsed(widget.now());
    final seconds = elapsed.inMilliseconds / 1000;
    final target = widget.target;
    final inTarget = seconds >= target.min && seconds <= target.max;
    final shown = seconds.toStringAsFixed(1);
    return ChunkyCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.brewTimer, style: text.labelLarge),
                Semantics(
                  liveRegion: !timer.isRunning,
                  child: Text(
                    l10n.brewSeconds(shown),
                    style: text.displaySmall?.copyWith(
                      color: !timer.isIdle && inTarget
                          ? DialInColors.roast
                          : null,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!timer.isIdle && !timer.isRunning) ...[
            StepButton(
              icon: Icons.restart_alt_rounded,
              label: l10n.brewTimerReset,
              onStep: widget.onReset,
            ),
            const SizedBox(width: 8),
          ],
          ChunkyButton(
            label: timer.isRunning ? l10n.brewTimerStop : l10n.brewTimerStart,
            color: timer.isRunning ? DialInColors.orange : DialInColors.yellow,
            leading: Icon(
              timer.isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded,
            ),
            onPressed: timer.isRunning ? widget.onStop : widget.onStart,
          ),
        ],
      ),
    );
  }
}
