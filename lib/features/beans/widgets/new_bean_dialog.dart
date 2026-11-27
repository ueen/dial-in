import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/roast_spectrum.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Quick-add for a bean: an optional title and the roast level. The full
/// bean screen (photo, roast date) arrives in Phase 3.
Future<Bean?> showNewBeanDialog(BuildContext context, WidgetRef ref) async {
  final draft = await showDialog<NewBean>(
    context: context,
    builder: (context) => const _NewBeanDialog(),
  );
  if (draft == null) return null;
  return ref.read(beanRepositoryProvider).add(draft);
}

class _NewBeanDialog extends StatefulWidget {
  const _NewBeanDialog();

  @override
  State<_NewBeanDialog> createState() => _NewBeanDialogState();
}

class _NewBeanDialogState extends State<_NewBeanDialog> {
  final _title = TextEditingController();
  RoastLevel _roast = RoastLevel.medium;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(
    context,
  ).pop(NewBean(title: _title.text, roastLevel: _roast));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(l10n.beanNew),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _title,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: l10n.beanTitleField,
                hintText: l10n.beanTitleHint,
              ),
            ),
            const SizedBox(height: 20),
            Text(l10n.beanRoastField, style: text.labelLarge),
            const SizedBox(height: 8),
            SizedBox(
              height: 64,
              child: RoastSpectrum(
                selected: _roast,
                onChanged: (r) => setState(() => _roast = r),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(l10n.roastName(_roast), style: text.titleMedium),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        ChunkyButton(label: l10n.actionAdd, onPressed: _save),
      ],
    );
  }
}
