// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brew_cues.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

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

String _$brewCuesHash() => r'0b88e636aee5ab13604df9037218049774ed7685';
