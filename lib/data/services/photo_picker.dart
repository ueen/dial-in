import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'photo_picker.g.dart';

enum PhotoSource { camera, gallery }

/// Thrown when the device can't take a photo (e.g. no camera, permission
/// denied).
class PhotoUnavailable implements Exception {
  const PhotoUnavailable(this.cause);

  final Object cause;

  @override
  String toString() => 'PhotoUnavailable($cause)';
}

/// Gets a photo from the camera or the gallery. Behind an interface so
/// tests (and later platforms) can swap it.
abstract interface class PhotoPicker {
  /// Whether [PhotoSource.camera] is worth offering here.
  bool get canUseCamera;

  /// The picked image's bytes, or `null` when the user cancelled.
  /// Throws [PhotoUnavailable].
  Future<Uint8List?> pick(PhotoSource source);
}

/// [PhotoPicker] on `image_picker`: camera/photos on mobile, the file
/// picker (or the phone camera) on web.
class ImagePickerPhotoPicker implements PhotoPicker {
  ImagePickerPhotoPicker([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Plenty for a crop down to the stored square (ADR 0008), and keeps the
  /// crop screen quick.
  static const double _maxSide = 1800;

  @override
  bool get canUseCamera => _picker.supportsImageSource(ImageSource.camera);

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    try {
      final file = await _picker.pickImage(
        source: switch (source) {
          PhotoSource.camera => ImageSource.camera,
          PhotoSource.gallery => ImageSource.gallery,
        },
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
