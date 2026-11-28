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
import 'package:go_router/go_router.dart';

/// Adds a bean ([beanId] `null`) or edits one: square label photo, optional
/// title, roast level and optional roast date (CLAUDE.md §11.3). Pops with
/// the saved [Bean], or `null` when cancelled or deleted.
class BeanEditorScreen extends ConsumerStatefulWidget {
  const BeanEditorScreen({this.beanId, super.key});

  final int? beanId;

  @override
  ConsumerState<BeanEditorScreen> createState() => _BeanEditorScreenState();
}

class _BeanEditorScreenState extends ConsumerState<BeanEditorScreen> {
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
    if (bean == null) return context.pop();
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
    if (mounted) context.pop(bean);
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
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? l10n.beanNew : l10n.beanEditTitle),
        actions: [
          if (!_isNew)
            IconButton(
              tooltip: l10n.actionDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _loading ? null : () => unawaited(_delete()),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          children: [
                            _photoSection(context),
                            const SizedBox(height: 20),
                            TextField(
                              controller: _title,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.done,
                              decoration: InputDecoration(
                                labelText: l10n.beanTitleField,
                                hintText: l10n.beanTitleHint,
                              ),
                            ),
                            const SizedBox(height: 24),
                            _roastSection(context),
                            const SizedBox(height: 24),
                            _roastDateSection(context),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: ChunkyButton(
                          label: l10n.actionSave,
                          size: ChunkyButtonSize.large,
                          expand: true,
                          onPressed: _saving ? null : () => unawaited(_save()),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _photoSection(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final canUseCamera = ref.watch(photoPickerProvider).canUseCamera;
    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 260),
          child: AspectRatio(
            aspectRatio: 1,
            child: ChunkySurface(
              color: DialInColors.cream,
              radius: 14,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: BeanImage(roast: _roast, photo: _photo),
              ),
            ),
          ),
        ),
        if (_photo == null) ...[
          const SizedBox(height: 8),
          Text(l10n.beanPhotoHint, style: text.bodySmall),
        ],
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            if (canUseCamera)
              ChunkyButton(
                label: l10n.beanPhotoCamera,
                leading: const Icon(Icons.photo_camera_rounded),
                onPressed: () => unawaited(_pickPhoto(PhotoSource.camera)),
              ),
            ChunkyButton(
              label: l10n.beanPhotoGallery,
              leading: const Icon(Icons.photo_library_rounded),
              color: canUseCamera
                  ? Theme.of(context).colorScheme.surfaceContainerLowest
                  : DialInColors.yellow,
              onPressed: () => unawaited(_pickPhoto(PhotoSource.gallery)),
            ),
            if (_photo != null)
              StepButton(
                icon: Icons.hide_image_outlined,
                label: l10n.beanPhotoRemove,
                onStep: _removePhoto,
              ),
          ],
        ),
      ],
    );
  }

  Widget _roastSection(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
        Center(child: Text(l10n.roastName(_roast), style: text.titleMedium)),
      ],
    );
  }

  Widget _roastDateSection(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final date = _roastDate;
    final age = BeanAge.of(roastDate: date, roast: _roast, now: DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.beanRoastDateField, style: text.labelLarge),
        const SizedBox(height: 8),
        Row(
          children: [
            ChunkyButton(
              label: date == null
                  ? l10n.beanRoastDateSet
                  : MaterialLocalizations.of(context).formatMediumDate(date),
              leading: const Icon(Icons.calendar_month_rounded),
              color: Theme.of(context).colorScheme.surfaceContainerLowest,
              onPressed: () => unawaited(_pickRoastDate()),
            ),
            if (date != null) ...[
              const SizedBox(width: 10),
              StepButton(
                icon: Icons.close_rounded,
                label: l10n.beanRoastDateClear,
                onStep: () => setState(() => _roastDate = null),
              ),
            ],
          ],
        ),
        if (age != null) ...[
          const SizedBox(height: 12),
          FreshnessChip(age: age, short: false),
          const SizedBox(height: 6),
          Text(switch (age.freshness) {
            Freshness.resting => l10n.freshnessRestingHint,
            Freshness.ideal => l10n.freshnessIdealHint,
            Freshness.fading => l10n.freshnessFadingHint,
          }, style: text.bodySmall),
        ],
      ],
    );
  }
}
