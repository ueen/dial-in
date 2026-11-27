import 'package:dial_in/core/widgets/dial.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// A demo grinder (0–9, 3 marks between numbers) to try the wheel in
/// Phase 1. The real grinder model and notation arrive in Phase 2.
class DialPreview extends StatefulWidget {
  const DialPreview({super.key});

  @override
  State<DialPreview> createState() => _DialPreviewState();
}

class _DialPreviewState extends State<DialPreview> {
  static const _subSteps = 3;
  static const int _perNumber = _subSteps + 1;
  static const int _perTurn = 10 * _perNumber;
  int _clicks = 2 * _perNumber + 1;

  String _readout(AppLocalizations l10n, [int? clicks]) {
    final c = clicks ?? _clicks;
    final turn = c ~/ _perTurn;
    final inTurn = c % _perTurn;
    final setting = '${inTurn ~/ _perNumber}.${inTurn % _perNumber}';
    return turn == 0 ? setting : '$setting · ${l10n.dialTurn(turn + 1)}';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final readout = _readout(context.l10n);
    return Column(
      children: [
        Text(readout, style: text.displayMedium),
        const SizedBox(height: 4),
        Text(
          context.l10n.dialPreviewHint,
          style: text.bodySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Center(
            child: Dial(
              value: _clicks,
              clicksPerTurn: _perTurn,
              clicksPerLabel: _perNumber,
              labelFor: (i) => '$i',
              minValue: 0,
              maxValue: 3 * _perTurn - 1,
              ghostValue: 2 * _perNumber + 2,
              semanticLabel: context.l10n.dialSemantics,
              semanticValueFor: (v) => _readout(context.l10n, v),
              onChanged: (v) => setState(() => _clicks = v),
            ),
          ),
        ),
      ],
    );
  }
}
