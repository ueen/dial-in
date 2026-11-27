import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/dial.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// The [Dial] set up for a [Grinder]: its numbers, clicks, limits and cap.
class GrinderDial extends StatelessWidget {
  const GrinderDial({
    required this.grinder,
    required this.clicks,
    required this.onChanged,
    this.ghost,
    super.key,
  });

  final Grinder grinder;
  final int clicks;
  final int? ghost;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final scale = grinder.scale;
    final l10n = context.l10n;
    return Dial(
      value: clicks,
      clicksPerTurn: scale.clicksPerTurn,
      clicksPerLabel: scale.stepsPerNumber,
      labelFor: (i) => '${scale.firstNumber + i}',
      minValue: scale.minClicks,
      maxValue: scale.maxClicks,
      ghostValue: ghost,
      capColor: grinderColor(grinder),
      semanticLabel: '${l10n.dialSemantics} ${grinder.name}',
      semanticValueFor: (v) => l10n.grind(scale, v),
      onChanged: onChanged,
    );
  }
}

/// Each grinder gets its own cap colour, picked from its id, so grinders
/// are easy to tell apart without setting anything up.
Color grinderColor(Grinder grinder) =>
    _capColors[grinder.id.abs() % _capColors.length];

const List<Color> _capColors = [
  DialInColors.yellow,
  DialInColors.lime,
  DialInColors.orange,
  DialInColors.latte,
];
