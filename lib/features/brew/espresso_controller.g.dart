// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'espresso_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The espresso being prepared for a bean (`null` = without beans). Kept
/// alive, so the recipe and a running shot timer survive leaving Brew.
///
/// Starts from the bean's last espresso or its plan (the recipe Taste & Fix
/// saved), whichever is newer, else the roast band's defaults (CLAUDE.md
/// §6.1), until the user edits it.

@ProviderFor(EspressoController)
final espressoControllerProvider = EspressoControllerFamily._();

/// The espresso being prepared for a bean (`null` = without beans). Kept
/// alive, so the recipe and a running shot timer survive leaving Brew.
///
/// Starts from the bean's last espresso or its plan (the recipe Taste & Fix
/// saved), whichever is newer, else the roast band's defaults (CLAUDE.md
/// §6.1), until the user edits it.
final class EspressoControllerProvider
    extends $NotifierProvider<EspressoController, EspressoDraft> {
  /// The espresso being prepared for a bean (`null` = without beans). Kept
  /// alive, so the recipe and a running shot timer survive leaving Brew.
  ///
  /// Starts from the bean's last espresso or its plan (the recipe Taste & Fix
  /// saved), whichever is newer, else the roast band's defaults (CLAUDE.md
  /// §6.1), until the user edits it.
  EspressoControllerProvider._({
    required EspressoControllerFamily super.from,
    required int? super.argument,
  }) : super(
         retry: null,
         name: r'espressoControllerProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$espressoControllerHash();

  @override
  String toString() {
    return r'espressoControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  EspressoController create() => EspressoController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EspressoDraft value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EspressoDraft>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is EspressoControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$espressoControllerHash() =>
    r'0e4a2f800f4849d972aea541e913d2d2c7cb427b';

/// The espresso being prepared for a bean (`null` = without beans). Kept
/// alive, so the recipe and a running shot timer survive leaving Brew.
///
/// Starts from the bean's last espresso or its plan (the recipe Taste & Fix
/// saved), whichever is newer, else the roast band's defaults (CLAUDE.md
/// §6.1), until the user edits it.

final class EspressoControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          EspressoController,
          EspressoDraft,
          EspressoDraft,
          EspressoDraft,
          int?
        > {
  EspressoControllerFamily._()
    : super(
        retry: null,
        name: r'espressoControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The espresso being prepared for a bean (`null` = without beans). Kept
  /// alive, so the recipe and a running shot timer survive leaving Brew.
  ///
  /// Starts from the bean's last espresso or its plan (the recipe Taste & Fix
  /// saved), whichever is newer, else the roast band's defaults (CLAUDE.md
  /// §6.1), until the user edits it.

  EspressoControllerProvider call(int? beanId) =>
      EspressoControllerProvider._(argument: beanId, from: this);

  @override
  String toString() => r'espressoControllerProvider';
}

/// The espresso being prepared for a bean (`null` = without beans). Kept
/// alive, so the recipe and a running shot timer survive leaving Brew.
///
/// Starts from the bean's last espresso or its plan (the recipe Taste & Fix
/// saved), whichever is newer, else the roast band's defaults (CLAUDE.md
/// §6.1), until the user edits it.

abstract class _$EspressoController extends $Notifier<EspressoDraft> {
  late final _$args = ref.$arg as int?;
  int? get beanId => _$args;

  EspressoDraft build(int? beanId);
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<EspressoDraft, EspressoDraft>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<EspressoDraft, EspressoDraft>,
              EspressoDraft,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(_$args));
  }
}

/// The time source, replaceable in tests.

@ProviderFor(clock)
final clockProvider = ClockProvider._();

/// The time source, replaceable in tests.

final class ClockProvider
    extends
        $FunctionalProvider<
          DateTime Function(),
          DateTime Function(),
          DateTime Function()
        >
    with $Provider<DateTime Function()> {
  /// The time source, replaceable in tests.
  ClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clockHash();

  @$internal
  @override
  $ProviderElement<DateTime Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DateTime Function() create(Ref ref) {
    return clock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime Function()>(value),
    );
  }
}

String _$clockHash() => r'3f65ad34ac6fcd532de9004042bdf2ed2bd85b13';
