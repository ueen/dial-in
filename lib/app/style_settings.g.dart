// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'style_settings.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The amount of skeuomorphic depth, switchable in the style lab so the owner
/// can compare looks across the whole app. Not persisted yet.

@ProviderFor(SurfaceDepthSetting)
final surfaceDepthSettingProvider = SurfaceDepthSettingProvider._();

/// The amount of skeuomorphic depth, switchable in the style lab so the owner
/// can compare looks across the whole app. Not persisted yet.
final class SurfaceDepthSettingProvider
    extends $NotifierProvider<SurfaceDepthSetting, SurfaceDepth> {
  /// The amount of skeuomorphic depth, switchable in the style lab so the owner
  /// can compare looks across the whole app. Not persisted yet.
  SurfaceDepthSettingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'surfaceDepthSettingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$surfaceDepthSettingHash();

  @$internal
  @override
  SurfaceDepthSetting create() => SurfaceDepthSetting();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SurfaceDepth value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SurfaceDepth>(value),
    );
  }
}

String _$surfaceDepthSettingHash() =>
    r'ba04eba0be2f62c35074644fee5014a949dc3836';

/// The amount of skeuomorphic depth, switchable in the style lab so the owner
/// can compare looks across the whole app. Not persisted yet.

abstract class _$SurfaceDepthSetting extends $Notifier<SurfaceDepth> {
  SurfaceDepth build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<SurfaceDepth, SurfaceDepth>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SurfaceDepth, SurfaceDepth>,
              SurfaceDepth,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
