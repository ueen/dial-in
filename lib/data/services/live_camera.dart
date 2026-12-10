import 'package:camera/camera.dart';
import 'package:dial_in/data/services/photo_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'live_camera.g.dart';

/// A live camera for the bean photo screen. Behind an interface so tests
/// can show a plain box instead of a camera feed.
abstract interface class LiveCamera {
  /// Starts the back camera. Throws [PhotoUnavailable] when there is none
  /// or access was denied.
  Future<void> open();

  /// Width ÷ height of [preview] as it is shown, upright.
  double get aspectRatio;

  /// The live picture, sized by its parent at [aspectRatio].
  Widget preview();

  /// Takes a photo: the JPEG's bytes. Throws [PhotoUnavailable].
  Future<Uint8List> shoot();

  /// Lets go of the camera (when leaving or when the app goes away).
  Future<void> close();
}

/// [LiveCamera] on the `camera` plugin (Android, iOS, web).
class PluginLiveCamera implements LiveCamera {
  CameraController? _controller;

  @override
  Future<void> open() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw const PhotoUnavailable('no camera');
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        // Plenty for the 720 px square (ADR 0008), and quick to decode.
        ResolutionPreset.veryHigh,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      _controller = controller;
      await controller.initialize();
    } on CameraException catch (e) {
      throw PhotoUnavailable(e);
    } on PlatformException catch (e) {
      throw PhotoUnavailable(e);
    }
  }

  CameraController get _ready {
    final c = _controller;
    if (c == null || !c.value.isInitialized) {
      throw const PhotoUnavailable('camera not open');
    }
    return c;
  }

  // CameraPreview shows the feed upright: the sensor's ratio turned
  // portrait (the app runs in portrait).
  @override
  double get aspectRatio => 1 / _ready.value.aspectRatio;

  @override
  Widget preview() => CameraPreview(_ready);

  @override
  Future<Uint8List> shoot() async {
    try {
      final file = await _ready.takePicture();
      return await file.readAsBytes();
    } on CameraException catch (e) {
      throw PhotoUnavailable(e);
    }
  }

  @override
  Future<void> close() async {
    final c = _controller;
    _controller = null;
    await c?.dispose();
  }
}

/// A fresh camera per photo screen.
@Riverpod(keepAlive: true)
LiveCamera Function() liveCamera(Ref ref) => PluginLiveCamera.new;
