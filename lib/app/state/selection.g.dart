// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'selection.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The bean picked in the work context, or `null` ("without beans", or the
/// picked bean no longer exists).

@ProviderFor(selectedBean)
final selectedBeanProvider = SelectedBeanProvider._();

/// The bean picked in the work context, or `null` ("without beans", or the
/// picked bean no longer exists).

final class SelectedBeanProvider
    extends $FunctionalProvider<Bean?, Bean?, Bean?>
    with $Provider<Bean?> {
  /// The bean picked in the work context, or `null` ("without beans", or the
  /// picked bean no longer exists).
  SelectedBeanProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedBeanProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedBeanHash();

  @$internal
  @override
  $ProviderElement<Bean?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Bean? create(Ref ref) {
    return selectedBean(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Bean? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Bean?>(value),
    );
  }
}

String _$selectedBeanHash() => r'2ee9e74f81169295e40af9127401c72b18c7c852';

/// The picked grinder, falling back to the first one the user set up.

@ProviderFor(selectedGrinder)
final selectedGrinderProvider = SelectedGrinderProvider._();

/// The picked grinder, falling back to the first one the user set up.

final class SelectedGrinderProvider
    extends $FunctionalProvider<Grinder?, Grinder?, Grinder?>
    with $Provider<Grinder?> {
  /// The picked grinder, falling back to the first one the user set up.
  SelectedGrinderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedGrinderProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedGrinderHash();

  @$internal
  @override
  $ProviderElement<Grinder?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Grinder? create(Ref ref) {
    return selectedGrinder(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Grinder? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Grinder?>(value),
    );
  }
}

String _$selectedGrinderHash() => r'a89eda93f16201ddf1151e10606bc38530e96241';

/// Saved settings for one bean × grinder × method, newest first.

@ProviderFor(grindHistory)
final grindHistoryProvider = GrindHistoryFamily._();

/// Saved settings for one bean × grinder × method, newest first.

final class GrindHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GrindSetting>>,
          List<GrindSetting>,
          Stream<List<GrindSetting>>
        >
    with
        $FutureModifier<List<GrindSetting>>,
        $StreamProvider<List<GrindSetting>> {
  /// Saved settings for one bean × grinder × method, newest first.
  GrindHistoryProvider._({
    required GrindHistoryFamily super.from,
    required ({int? beanId, int grinderId, BrewMethod method}) super.argument,
  }) : super(
         retry: null,
         name: r'grindHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$grindHistoryHash();

  @override
  String toString() {
    return r'grindHistoryProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<GrindSetting>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<GrindSetting>> create(Ref ref) {
    final argument =
        this.argument as ({int? beanId, int grinderId, BrewMethod method});
    return grindHistory(
      ref,
      beanId: argument.beanId,
      grinderId: argument.grinderId,
      method: argument.method,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GrindHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$grindHistoryHash() => r'9f081f4e8729c7c0814a9ff34287e0d32c0fbda9';

/// Saved settings for one bean × grinder × method, newest first.

final class GrindHistoryFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<GrindSetting>>,
          ({int? beanId, int grinderId, BrewMethod method})
        > {
  GrindHistoryFamily._()
    : super(
        retry: null,
        name: r'grindHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Saved settings for one bean × grinder × method, newest first.

  GrindHistoryProvider call({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
  }) => GrindHistoryProvider._(
    argument: (beanId: beanId, grinderId: grinderId, method: method),
    from: this,
  );

  @override
  String toString() => r'grindHistoryProvider';
}

/// Saved settings on one grinder for every bean, newest first; one
/// [method] only if given.

@ProviderFor(grinderHistory)
final grinderHistoryProvider = GrinderHistoryFamily._();

/// Saved settings on one grinder for every bean, newest first; one
/// [method] only if given.

final class GrinderHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GrindSetting>>,
          List<GrindSetting>,
          Stream<List<GrindSetting>>
        >
    with
        $FutureModifier<List<GrindSetting>>,
        $StreamProvider<List<GrindSetting>> {
  /// Saved settings on one grinder for every bean, newest first; one
  /// [method] only if given.
  GrinderHistoryProvider._({
    required GrinderHistoryFamily super.from,
    required ({int grinderId, BrewMethod? method}) super.argument,
  }) : super(
         retry: null,
         name: r'grinderHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$grinderHistoryHash();

  @override
  String toString() {
    return r'grinderHistoryProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<GrindSetting>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<GrindSetting>> create(Ref ref) {
    final argument = this.argument as ({int grinderId, BrewMethod? method});
    return grinderHistory(
      ref,
      grinderId: argument.grinderId,
      method: argument.method,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GrinderHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$grinderHistoryHash() => r'bbae5276d2ffd7f4b98aa8b62e1c334a7682fc81';

/// Saved settings on one grinder for every bean, newest first; one
/// [method] only if given.

final class GrinderHistoryFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<GrindSetting>>,
          ({int grinderId, BrewMethod? method})
        > {
  GrinderHistoryFamily._()
    : super(
        retry: null,
        name: r'grinderHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Saved settings on one grinder for every bean, newest first; one
  /// [method] only if given.

  GrinderHistoryProvider call({required int grinderId, BrewMethod? method}) =>
      GrinderHistoryProvider._(
        argument: (grinderId: grinderId, method: method),
        from: this,
      );

  @override
  String toString() => r'grinderHistoryProvider';
}

/// The brew process handed to Taste & Fix, if any.

@ProviderFor(currentBrew)
final currentBrewProvider = CurrentBrewProvider._();

/// The brew process handed to Taste & Fix, if any.

final class CurrentBrewProvider
    extends $FunctionalProvider<AsyncValue<Brew?>, Brew?, Stream<Brew?>>
    with $FutureModifier<Brew?>, $StreamProvider<Brew?> {
  /// The brew process handed to Taste & Fix, if any.
  CurrentBrewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentBrewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentBrewHash();

  @$internal
  @override
  $StreamProviderElement<Brew?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Brew?> create(Ref ref) {
    return currentBrew(ref);
  }
}

String _$currentBrewHash() => r'07f70a5efc9431a6694ca12a38a873c935142b93';

/// The newest brew for a bean × method, to start the next one from.

@ProviderFor(latestBrew)
final latestBrewProvider = LatestBrewFamily._();

/// The newest brew for a bean × method, to start the next one from.

final class LatestBrewProvider
    extends $FunctionalProvider<AsyncValue<Brew?>, Brew?, Stream<Brew?>>
    with $FutureModifier<Brew?>, $StreamProvider<Brew?> {
  /// The newest brew for a bean × method, to start the next one from.
  LatestBrewProvider._({
    required LatestBrewFamily super.from,
    required ({int? beanId, BrewMethod method}) super.argument,
  }) : super(
         retry: null,
         name: r'latestBrewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$latestBrewHash();

  @override
  String toString() {
    return r'latestBrewProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<Brew?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Brew?> create(Ref ref) {
    final argument = this.argument as ({int? beanId, BrewMethod method});
    return latestBrew(ref, beanId: argument.beanId, method: argument.method);
  }

  @override
  bool operator ==(Object other) {
    return other is LatestBrewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$latestBrewHash() => r'3ff422a6b33e3a555d935c91f9352c73a42f33fb';

/// The newest brew for a bean × method, to start the next one from.

final class LatestBrewFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<Brew?>,
          ({int? beanId, BrewMethod method})
        > {
  LatestBrewFamily._()
    : super(
        retry: null,
        name: r'latestBrewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The newest brew for a bean × method, to start the next one from.

  LatestBrewProvider call({required int? beanId, required BrewMethod method}) =>
      LatestBrewProvider._(
        argument: (beanId: beanId, method: method),
        from: this,
      );

  @override
  String toString() => r'latestBrewProvider';
}

/// The last brews for a bean × method, newest first; every bean's with
/// [allBeans].

@ProviderFor(brewHistory)
final brewHistoryProvider = BrewHistoryFamily._();

/// The last brews for a bean × method, newest first; every bean's with
/// [allBeans].

final class BrewHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Brew>>,
          List<Brew>,
          Stream<List<Brew>>
        >
    with $FutureModifier<List<Brew>>, $StreamProvider<List<Brew>> {
  /// The last brews for a bean × method, newest first; every bean's with
  /// [allBeans].
  BrewHistoryProvider._({
    required BrewHistoryFamily super.from,
    required ({int? beanId, BrewMethod method, bool allBeans}) super.argument,
  }) : super(
         retry: null,
         name: r'brewHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$brewHistoryHash();

  @override
  String toString() {
    return r'brewHistoryProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<Brew>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Brew>> create(Ref ref) {
    final argument =
        this.argument as ({int? beanId, BrewMethod method, bool allBeans});
    return brewHistory(
      ref,
      beanId: argument.beanId,
      method: argument.method,
      allBeans: argument.allBeans,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BrewHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$brewHistoryHash() => r'1d87c332b5bf293f724cf97e567f513d9709de66';

/// The last brews for a bean × method, newest first; every bean's with
/// [allBeans].

final class BrewHistoryFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<Brew>>,
          ({int? beanId, BrewMethod method, bool allBeans})
        > {
  BrewHistoryFamily._()
    : super(
        retry: null,
        name: r'brewHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The last brews for a bean × method, newest first; every bean's with
  /// [allBeans].

  BrewHistoryProvider call({
    required int? beanId,
    required BrewMethod method,
    bool allBeans = false,
  }) => BrewHistoryProvider._(
    argument: (beanId: beanId, method: method, allBeans: allBeans),
    from: this,
  );

  @override
  String toString() => r'brewHistoryProvider';
}

/// Finished brews that recorded their grind, newest first.

@ProviderFor(goodBrews)
final goodBrewsProvider = GoodBrewsFamily._();

/// Finished brews that recorded their grind, newest first.

final class GoodBrewsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Brew>>,
          List<Brew>,
          Stream<List<Brew>>
        >
    with $FutureModifier<List<Brew>>, $StreamProvider<List<Brew>> {
  /// Finished brews that recorded their grind, newest first.
  GoodBrewsProvider._({
    required GoodBrewsFamily super.from,
    required ({int? beanId, int grinderId, BrewMethod method}) super.argument,
  }) : super(
         retry: null,
         name: r'goodBrewsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$goodBrewsHash();

  @override
  String toString() {
    return r'goodBrewsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<Brew>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Brew>> create(Ref ref) {
    final argument =
        this.argument as ({int? beanId, int grinderId, BrewMethod method});
    return goodBrews(
      ref,
      beanId: argument.beanId,
      grinderId: argument.grinderId,
      method: argument.method,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GoodBrewsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$goodBrewsHash() => r'5d2de4edce4b9bf22d8e4c6068a0037211d07018';

/// Finished brews that recorded their grind, newest first.

final class GoodBrewsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<Brew>>,
          ({int? beanId, int grinderId, BrewMethod method})
        > {
  GoodBrewsFamily._()
    : super(
        retry: null,
        name: r'goodBrewsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Finished brews that recorded their grind, newest first.

  GoodBrewsProvider call({
    required int? beanId,
    required int grinderId,
    required BrewMethod method,
  }) => GoodBrewsProvider._(
    argument: (beanId: beanId, grinderId: grinderId, method: method),
    from: this,
  );

  @override
  String toString() => r'goodBrewsProvider';
}

/// Whether Brew's history lists every bean's brews instead of only the
/// picked bean's (CLAUDE.md §21). Remembered across starts.

@ProviderFor(HistoryAllBeans)
final historyAllBeansProvider = HistoryAllBeansProvider._();

/// Whether Brew's history lists every bean's brews instead of only the
/// picked bean's (CLAUDE.md §21). Remembered across starts.
final class HistoryAllBeansProvider
    extends $NotifierProvider<HistoryAllBeans, bool> {
  /// Whether Brew's history lists every bean's brews instead of only the
  /// picked bean's (CLAUDE.md §21). Remembered across starts.
  HistoryAllBeansProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyAllBeansProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyAllBeansHash();

  @$internal
  @override
  HistoryAllBeans create() => HistoryAllBeans();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$historyAllBeansHash() => r'784189a2484021738a367196a57fbd4a80533dce';

/// Whether Brew's history lists every bean's brews instead of only the
/// picked bean's (CLAUDE.md §21). Remembered across starts.

abstract class _$HistoryAllBeans extends $Notifier<bool> {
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
