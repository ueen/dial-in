import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'photo_picker.g.dart';

/// Thrown when the device can't take or pick a photo (e.g. no camera,
/// permission denied).
class PhotoUnavailable implements Exception {
  const PhotoUnavailable(this.cause);

  final Object cause;

  @override
  String toString() => 'PhotoUnavailable($cause)';
}

/// Picks a photo from the gallery. Behind an interface so tests can swap
/// it. The camera is `LiveCamera`, with the frame on the preview.
// A seam for tests, like the other services.
// ignore: one_member_abstracts
abstract interface class PhotoPicker {
  /// The picked image's bytes, or `null` when the user cancelled.
  /// Throws [PhotoUnavailable].
  Future<Uint8List?> pickFromGallery();
}

/// [PhotoPicker] on `image_picker`: photos on mobile, the file picker on
/// web.
class ImagePickerPhotoPicker implements PhotoPicker {
  ImagePickerPhotoPicker([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Plenty for a crop down to the stored square (ADR 0008), and keeps the
  /// adjust view quick.
  static const double _maxSide = 1800;

  @override
  Future<Uint8List?> pickFromGallery() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: _maxSide,
        maxHeight: _maxSide,
        imageQuality: 92,
        requestFullMetadata: false,
      );
      return file?.readAsBytes();
    } on PlatformException catch (e) {
      throw PhotoUnavailable(e);
    }
  }
}

@Riverpod(keepAlive: true)
PhotoPicker photoPicker(Ref ref) => ImagePickerPhotoPicker();
