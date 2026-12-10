// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bean_photo_flow.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(cutPhoto)
final cutPhotoProvider = CutPhotoProvider._();

final class CutPhotoProvider
    extends $FunctionalProvider<CutPhoto, CutPhoto, CutPhoto>
    with $Provider<CutPhoto> {
  CutPhotoProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cutPhotoProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cutPhotoHash();

  @$internal
  @override
  $ProviderElement<CutPhoto> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CutPhoto create(Ref ref) {
    return cutPhoto(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CutPhoto value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CutPhoto>(value),
    );
  }
}

String _$cutPhotoHash() => r'ad8daa268dea7991a63930994add16d75b2f1d79';
