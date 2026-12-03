import 'dart:async';
import 'dart:typed_data';

import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/number_stepper.dart';
import 'package:dial_in/core/widgets/roast_spectrum.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/data/services/photo_picker.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/beans/bean_age.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/features/beans/photo/bean_photo_flow.dart';
import 'package:dial_in/features/beans/widgets/bean_photo.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens the bean editor as a compact bottom sheet (CLAUDE.md §16.1) for a
/// new bean ([beanId] `null`) or an existing one. Completes with the saved
/// [Bean], or `null` when cancelled or deleted.
Future<Bean?> showBeanEditor(BuildContext context, {int? beanId}) =>
    showModalBottomSheet<Bean>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => BeanEditorSheet(beanId: beanId),
    );

/// Square label photo (optional, a big "+" when empty), optional title,
/// roast level and optional roast date (CLAUDE.md §11.3, §16.1).
class BeanEditorSheet extends ConsumerStatefulWidget {
  const BeanEditorSheet({this.beanId, super.key});

  final int? beanId;

  @override
  ConsumerState<BeanEditorSheet> createState() => _BeanEditorSheetState();
}

class _BeanEditorSheetState extends ConsumerState<BeanEditorSheet> {
  final _title = TextEditingController();
  RoastLevel _roast = RoastLevel.medium;
  DateTime? _roastDate;
  Uint8List? _photo;
  bool _photoChanged = false;
  late bool _loading = widget.beanId != null;
  bool _saving = false;

  bool get _isNew => widget.beanId == null;

  @override
  void initState() {
    super.initState();
    final id = widget.beanId;
    if (id != null) unawaited(_load(id));
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _load(int id) async {
    final repo = ref.read(beanRepositoryProvider);
    final bean = await repo.byId(id);
    final photo = bean != null && bean.hasPhoto
        ? await repo.watchPhoto(id).first
        : null;
    if (!mounted) return;
    if (bean == null) return Navigator.of(context).pop();
    setState(() {
      _title.text = bean.title ?? '';
      _roast = bean.roastLevel;
      _roastDate = bean.roastDate;
      _photo = photo;
      _loading = false;
    });
  }

  Future<void> _pickPhoto(PhotoSource source) async {
    final jpeg = await pickBeanPhoto(context, ref, source);
    if (jpeg == null || !mounted) return;
    setState(() {
      _photo = jpeg;
      _photoChanged = true;
    });
  }

  void _removePhoto() => setState(() {
    _photo = null;
    _photoChanged = true;
  });

  Future<void> _pickRoastDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _roastDate ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _roastDate = picked);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final repo = ref.read(beanRepositoryProvider);
    final draft = BeanDraft(
      title: _title.text,
      roastLevel: _roast,
      roastDate: _roastDate,
    );
    final id = widget.beanId;
    final Bean bean;
    if (id == null) {
      bean = await repo.add(draft);
      if (_photo != null) await repo.setPhoto(bean.id, _photo);
    } else {
      bean = await repo.update(id, draft);
      if (_photoChanged) await repo.setPhoto(id, _photo);
    }
    if (mounted) Navigator.of(context).pop(bean);
  }

  Future<void> _delete() async {
    final id = widget.beanId;
    if (id == null) return;
    final l10n = context.l10n;
    final title = _title.text.trim();
    final name = title.isEmpty ? l10n.beanUntitled(id) : title;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.beanDeleteTitle(name)),
        content: Text(l10n.beanDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          ChunkyButton(
            label: l10n.actionDelete,
            color: DialInColors.orange,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final selection = ref.read(workContextControllerProvider.notifier);
    await ref.read(beanRepositoryProvider).delete(id);
    if (ref.read(workContextControllerProvider).beanId == id) {
      selection.selectBean(null);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    if (_loading) {
      return const SizedBox(
        height: 240,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isNew ? l10n.beanNew : l10n.beanEditTitle,
                        style: text.titleLarge,
                      ),
                    ),
                    if (!_isNew)
                      IconButton(
                        tooltip: l10n.actionDelete,
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () => unawaited(_delete()),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox.square(dimension: 120, child: _photoSquare()),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _title,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              labelText: l10n.beanTitleField,
                              hintText: l10n.beanTitleHint,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _roastDateRow(context),
                        ],
                      ),
                    ),
                  ],
                ),
                _freshness(context),
                const SizedBox(height: 16),
                Text(l10n.beanRoastField, style: text.labelLarge),
                const SizedBox(height: 6),
                SizedBox(
                  height: 56,
                  child: RoastSpectrum(
                    selected: _roast,
                    onChanged: (r) => setState(() => _roast = r),
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(l10n.roastName(_roast), style: text.titleSmall),
                ),
                const SizedBox(height: 16),
                ChunkyButton(
                  label: l10n.actionSave,
                  size: ChunkyButtonSize.large,
                  expand: true,
                  onPressed: _saving ? null : () => unawaited(_save()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The photo, or a big "+" that says a photo can be added (optional).
  /// Tapping it offers camera and photos.
  Widget _photoSquare() {
    final l10n = context.l10n;
    final ink = Theme.of(context).colorScheme.onSurface;
    final canUseCamera = ref.watch(photoPickerProvider).canUseCamera;
    final photo = _photo;
    return MenuAnchor(
      menuChildren: [
        if (canUseCamera)
          MenuItemButton(
            leadingIcon: const Icon(Icons.photo_camera_rounded),
            onPressed: () => unawaited(_pickPhoto(PhotoSource.camera)),
            child: Text(l10n.beanPhotoCamera),
          ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.photo_library_rounded),
          onPressed: () => unawaited(_pickPhoto(PhotoSource.gallery)),
          child: Text(l10n.beanPhotoGallery),
        ),
      ],
      builder: (context, menu, _) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Semantics(
              button: true,
              label: photo == null ? l10n.beanPhotoAdd : l10n.beanPhotoChange,
              excludeSemantics: true,
              child: GestureDetector(
                onTap: () => menu.isOpen ? menu.close() : menu.open(),
                child: ChunkySurface(
                  color: DialInColors.cream,
                  radius: 14,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: photo != null
                        ? BeanImage(roast: _roast, photo: photo)
                        : Center(
                            child: Icon(
                              Icons.add_rounded,
                              size: 64,
                              color: ink.withValues(alpha: 0.7),
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
          if (photo != null)
            Positioned(
              top: -8,
              right: -8,
              child: StepButton(
                icon: Icons.close_rounded,
                label: l10n.beanPhotoRemove,
                size: 32,
                onStep: _removePhoto,
              ),
            ),
        ],
      ),
    );
  }

  Widget _roastDateRow(BuildContext context) {
    final l10n = context.l10n;
    final date = _roastDate;
    return Row(
      children: [
        Flexible(
          child: ChunkyButton(
            label: date == null
                ? l10n.beanRoastDateSet
                : MaterialLocalizations.of(context).formatMediumDate(date),
            leading: const Icon(Icons.calendar_month_rounded),
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            onPressed: () => unawaited(_pickRoastDate()),
          ),
        ),
        if (date != null) ...[
          const SizedBox(width: 8),
          StepButton(
            icon: Icons.close_rounded,
            label: l10n.beanRoastDateClear,
            size: 36,
            onStep: () => setState(() => _roastDate = null),
          ),
        ],
      ],
    );
  }

  Widget _freshness(BuildContext context) {
    final l10n = context.l10n;
    final age = BeanAge.of(
      roastDate: _roastDate,
      roast: _roast,
      now: DateTime.now(),
    );
    if (age == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          FreshnessChip(age: age),
          const SizedBox(width: 10),
          Expanded(
            child: Text(switch (age.freshness) {
              Freshness.resting => l10n.freshnessRestingHint,
              Freshness.ideal => l10n.freshnessIdealHint,
              Freshness.fading => l10n.freshnessFadingHint,
            }, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
