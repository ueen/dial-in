// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bean_photo_flow.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(cropPhoto)
final cropPhotoProvider = CropPhotoProvider._();

final class CropPhotoProvider
    extends $FunctionalProvider<CropPhoto, CropPhoto, CropPhoto>
    with $Provider<CropPhoto> {
  CropPhotoProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cropPhotoProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cropPhotoHash();

  @$internal
  @override
  $ProviderElement<CropPhoto> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CropPhoto create(Ref ref) {
    return cropPhoto(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CropPhoto value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CropPhoto>(value),
    );
  }
}

String _$cropPhotoHash() => r'0386c197528d0b61f63d223f6bff4a491a96437c';
