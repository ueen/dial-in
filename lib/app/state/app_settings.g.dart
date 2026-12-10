// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the grinder and the filter guide buzz. On by default;
/// remembered across starts. Drives [Haptics.enabled].

@ProviderFor(HapticsOn)
final hapticsOnProvider = HapticsOnProvider._();

/// Whether the grinder and the filter guide buzz. On by default;
/// remembered across starts. Drives [Haptics.enabled].
final class HapticsOnProvider extends $NotifierProvider<HapticsOn, bool> {
  /// Whether the grinder and the filter guide buzz. On by default;
  /// remembered across starts. Drives [Haptics.enabled].
  HapticsOnProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hapticsOnProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hapticsOnHash();

  @$internal
  @override
  HapticsOn create() => HapticsOn();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$hapticsOnHash() => r'2727fc91f4e031afc7712d12d0a58c6af732a8c1';

/// Whether the grinder and the filter guide buzz. On by default;
/// remembered across starts. Drives [Haptics.enabled].

abstract class _$HapticsOn extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
