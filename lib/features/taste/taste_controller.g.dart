// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'taste_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The brew's grinder and grind, or the picked grinder at its position.

@ProviderFor(tasteContext)
final tasteContextProvider = TasteContextProvider._();

/// The brew's grinder and grind, or the picked grinder at its position.

final class TasteContextProvider
    extends $FunctionalProvider<TasteContext, TasteContext, TasteContext>
    with $Provider<TasteContext> {
  /// The brew's grinder and grind, or the picked grinder at its position.
  TasteContextProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tasteContextProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tasteContextHash();

  @$internal
  @override
  $ProviderElement<TasteContext> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TasteContext create(Ref ref) {
    return tasteContext(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TasteContext value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TasteContext>(value),
    );
  }
}

String _$tasteContextHash() => r'e6f1c806c7fe1ebcc27d3502c7bdcd44baf44654';

/// Taste & Fix rounds for a bean × method, newest first (the session's
/// history, §7); every bean's with [allBeans], every method's without a
/// [method].

@ProviderFor(tasteHistory)
final tasteHistoryProvider = TasteHistoryFamily._();

/// Taste & Fix rounds for a bean × method, newest first (the session's
/// history, §7); every bean's with [allBeans], every method's without a
/// [method].

final class TasteHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TasteRound>>,
          List<TasteRound>,
          Stream<List<TasteRound>>
        >
    with $FutureModifier<List<TasteRound>>, $StreamProvider<List<TasteRound>> {
  /// Taste & Fix rounds for a bean × method, newest first (the session's
  /// history, §7); every bean's with [allBeans], every method's without a
  /// [method].
  TasteHistoryProvider._({
    required TasteHistoryFamily super.from,
    required ({int? beanId, BrewMethod? method, bool allBeans}) super.argument,
  }) : super(
         retry: null,
         name: r'tasteHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$tasteHistoryHash();

  @override
  String toString() {
    return r'tasteHistoryProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<TasteRound>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TasteRound>> create(Ref ref) {
    final argument =
        this.argument as ({int? beanId, BrewMethod? method, bool allBeans});
    return tasteHistory(
      ref,
      beanId: argument.beanId,
      method: argument.method,
      allBeans: argument.allBeans,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TasteHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$tasteHistoryHash() => r'6952e4ebd50d1a3410425850a3c04580dc7dec98';

/// Taste & Fix rounds for a bean × method, newest first (the session's
/// history, §7); every bean's with [allBeans], every method's without a
/// [method].

final class TasteHistoryFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<TasteRound>>,
          ({int? beanId, BrewMethod? method, bool allBeans})
        > {
  TasteHistoryFamily._()
    : super(
        retry: null,
        name: r'tasteHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Taste & Fix rounds for a bean × method, newest first (the session's
  /// history, §7); every bean's with [allBeans], every method's without a
  /// [method].

  TasteHistoryProvider call({
    required int? beanId,
    required BrewMethod? method,
    bool allBeans = false,
  }) => TasteHistoryProvider._(
    argument: (beanId: beanId, method: method, allBeans: allBeans),
    from: this,
  );

  @override
  String toString() => r'tasteHistoryProvider';
}

/// The taste picked on the grid (or channeling); `null` until one is
/// tapped. A new brew process starts with nothing picked.

@ProviderFor(TasteController)
final tasteControllerProvider = TasteControllerProvider._();

/// The taste picked on the grid (or channeling); `null` until one is
/// tapped. A new brew process starts with nothing picked.
final class TasteControllerProvider
    extends $NotifierProvider<TasteController, Taste?> {
  /// The taste picked on the grid (or channeling); `null` until one is
  /// tapped. A new brew process starts with nothing picked.
  TasteControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tasteControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tasteControllerHash();

  @$internal
  @override
  TasteController create() => TasteController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Taste? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Taste?>(value),
    );
  }
}

String _$tasteControllerHash() => r'5c5a8b7a80fe6d24639fd39dfe5a07bac25570e5';

/// The taste picked on the grid (or channeling); `null` until one is
/// tapped. A new brew process starts with nothing picked.

abstract class _$TasteController extends $Notifier<Taste?> {
  Taste? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<Taste?, Taste?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Taste?, Taste?>,
              Taste?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
