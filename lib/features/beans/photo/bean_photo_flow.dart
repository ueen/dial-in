import 'dart:typed_data';

import 'package:dial_in/data/services/photo_picker.dart';
import 'package:dial_in/features/beans/photo/crop_screen.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bean_photo_flow.g.dart';

/// Turns a picked image into the stored square photo, or `null` when the
/// user backs out. The crop screen in the app; tests swap it.
typedef CropPhoto =
    Future<Uint8List?> Function(BuildContext context, Uint8List image);

@Riverpod(keepAlive: true)
CropPhoto cropPhoto(Ref ref) => showCropScreen;

/// Pick → crop → square JPEG. `null` when cancelled or when it failed (the
/// user is told why).
Future<Uint8List?> pickBeanPhoto(
  BuildContext context,
  WidgetRef ref,
  PhotoSource source,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final Uint8List? picked;
  try {
    picked = await ref.read(photoPickerProvider).pick(source);
  } on PhotoUnavailable {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.beanPhotoUnavailable)),
    );
    return null;
  }
  if (picked == null || !context.mounted) return null;
  return ref.read(cropPhotoProvider)(context, picked);
}
