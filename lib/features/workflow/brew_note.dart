import 'dart:async';

import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The note Taste & Fix left for the next brew of this bean × method,
/// shown on Grind and Brew (CLAUDE.md §16). Tap to edit; × clears it.
/// Without a bean, it is the note for brews without one.
class BrewNoteCard extends ConsumerWidget {
  const BrewNoteCard({
    required this.beanId,
    required this.method,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final int? beanId;
  final BrewMethod method;

  /// Around the card, only when there is one.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final beanId = this.beanId;
    final note = ref
        .watch(brewNoteProvider(beanId: beanId, method: method))
        .value;
    // Grows in and out instead of popping in once the note has loaded.
    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: note == null
            ? const SizedBox(width: double.infinity)
            : KeyedSubtree(
                key: const ValueKey('note'),
                child: _card(context, ref, note),
              ),
      ),
    );
  }

  Widget _card(BuildContext context, WidgetRef ref, String note) {
    final beanId = this.beanId;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final repo = ref.read(brewNoteRepositoryProvider);
    return Padding(
      padding: padding,
      child: ChunkyCard(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        semanticLabel: '${l10n.brewNoteLabel}: $note. ${l10n.brewNoteEdit}',
        onTap: () => unawaited(
          _edit(context, note, (v) async {
            await repo.write(beanId: beanId, method: method, note: v);
          }),
        ),
        child: Row(
          children: [
            const Icon(Icons.sticky_note_2_outlined),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.brewNoteLabel, style: text.labelMedium),
                  Text(
                    note,
                    style: text.bodyMedium,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.brewNoteClear,
              icon: const Icon(Icons.close_rounded),
              onPressed: () => unawaited(
                repo.write(beanId: beanId, method: method, note: null),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _edit(
    BuildContext context,
    String note,
    Future<void> Function(String) onSave,
  ) async {
    final l10n = context.l10n;
    final field = TextEditingController(text: note);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.brewNoteEdit),
        content: TextField(
          controller: field,
          autofocus: true,
          minLines: 2,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: l10n.brewNoteHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.actionCancel),
          ),
          ChunkyButton(
            label: l10n.actionSave,
            onPressed: () => Navigator.of(context).pop(field.text),
          ),
        ],
      ),
    );
    field.dispose();
    if (result != null) await onSave(result);
  }
}
