// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_camera.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A fresh camera per photo screen.

@ProviderFor(liveCamera)
final liveCameraProvider = LiveCameraProvider._();

/// A fresh camera per photo screen.

final class LiveCameraProvider
    extends
        $FunctionalProvider<
          LiveCamera Function(),
          LiveCamera Function(),
          LiveCamera Function()
        >
    with $Provider<LiveCamera Function()> {
  /// A fresh camera per photo screen.
  LiveCameraProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveCameraProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveCameraHash();

  @$internal
  @override
  $ProviderElement<LiveCamera Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LiveCamera Function() create(Ref ref) {
    return liveCamera(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LiveCamera Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LiveCamera Function()>(value),
    );
  }
}

String _$liveCameraHash() => r'855951d82730ca3e971d5d86e52a2704598e8cd0';
