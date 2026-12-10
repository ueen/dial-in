import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/dial.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// The [Dial] set up for a [Grinder]: its numbers, clicks, limits and cap.
class GrinderDial extends StatelessWidget {
  const GrinderDial({
    required this.grinder,
    required this.ticks,
    required this.onChanged,
    this.ghost,
    this.marks = const [],
    this.onCapTap,
    this.onGhostTap,
    super.key,
  });

  final Grinder grinder;

  /// The position, in ticks like [ghost] and [marks].
  final int ticks;
  final int? ghost;

  /// Good settings, drawn as a shotgun pattern per method.
  final List<DialMark> marks;
  final ValueChanged<int>? onChanged;

  /// A tap on the cap: back to the last setting.
  final VoidCallback? onCapTap;

  /// A tap on the [ghost] ring.
  final VoidCallback? onGhostTap;

  @override
  Widget build(BuildContext context) {
    final scale = grinder.scale;
    final l10n = context.l10n;
    return Dial(
      value: ticks,
      clicksPerTurn: scale.clicksPerTurn,
      clicksPerLabel: scale.stepsPerNumber,
      labelFor: (i) => '${scale.firstNumber + i}',
      ticksPerClick: GrinderScale.ticksPerClick,
      continuous: scale.continuous,
      minValue: scale.minTicks,
      maxValue: scale.maxTicks,
      // Numbers grow clockwise on the face, and the face turns under a
      // fixed pointer: turning it clockwise brings lower numbers to it.
      finerTurn: scale.higherIsFiner
          ? TurnDirection.counterclockwise
          : TurnDirection.clockwise,
      finerLabel: l10n.grindFiner,
      ghostValue: ghost,
      marks: marks,
      capColor: grinderColor(grinder),
      semanticLabel: '${l10n.dialSemantics} ${grinder.name}',
      semanticValueFor: (v) => l10n.grind(scale, v),
      onChanged: onChanged,
      onCapTap: onCapTap,
      onGhostTap: onGhostTap,
      capTapHint: l10n.grindCapTapHint,
    );
  }
}

/// Each grinder gets its own cap colour, picked from its id, so grinders
/// are easy to tell apart without setting anything up.
Color grinderColor(Grinder grinder) =>
    _capColors[grinder.id.abs() % _capColors.length];

const List<Color> _capColors = [
  DialInColors.yellow,
  DialInColors.orange,
  DialInColors.water,
  DialInColors.latte,
];
