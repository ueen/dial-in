// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brew_cues.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The guide's [CueMode], switched in its app bar. Vibrate by default; it
/// lasts while the app runs.

@ProviderFor(CueModeSetting)
final cueModeSettingProvider = CueModeSettingProvider._();

/// The guide's [CueMode], switched in its app bar. Vibrate by default; it
/// lasts while the app runs.
final class CueModeSettingProvider
    extends $NotifierProvider<CueModeSetting, CueMode> {
  /// The guide's [CueMode], switched in its app bar. Vibrate by default; it
  /// lasts while the app runs.
  CueModeSettingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cueModeSettingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cueModeSettingHash();

  @$internal
  @override
  CueModeSetting create() => CueModeSetting();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CueMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CueMode>(value),
    );
  }
}

String _$cueModeSettingHash() => r'a99420fcc4a22eefdcaaf9e0fa9fe08acd99df70';

/// The guide's [CueMode], switched in its app bar. Vibrate by default; it
/// lasts while the app runs.

abstract class _$CueModeSetting extends $Notifier<CueMode> {
  CueMode build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<CueMode, CueMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CueMode, CueMode>,
              CueMode,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

@ProviderFor(brewCues)
final brewCuesProvider = BrewCuesProvider._();

final class BrewCuesProvider
    extends $FunctionalProvider<BrewCues, BrewCues, BrewCues>
    with $Provider<BrewCues> {
  BrewCuesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'brewCuesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$brewCuesHash();

  @$internal
  @override
  $ProviderElement<BrewCues> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BrewCues create(Ref ref) {
    return brewCues(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BrewCues value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BrewCues>(value),
    );
  }
}

String _$brewCuesHash() => r'c4c7711c1080fd5b432c7e5f9515afbc1d274d76';
