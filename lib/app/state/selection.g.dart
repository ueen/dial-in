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

/// Saved settings on one grinder × method for every bean, newest first.

@ProviderFor(grinderHistory)
final grinderHistoryProvider = GrinderHistoryFamily._();

/// Saved settings on one grinder × method for every bean, newest first.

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
  /// Saved settings on one grinder × method for every bean, newest first.
  GrinderHistoryProvider._({
    required GrinderHistoryFamily super.from,
    required ({int grinderId, BrewMethod method}) super.argument,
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
    final argument = this.argument as ({int grinderId, BrewMethod method});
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

String _$grinderHistoryHash() => r'7f76c0f75fe2e54e57024544d4e629eb4ca55ceb';

/// Saved settings on one grinder × method for every bean, newest first.

final class GrinderHistoryFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<GrindSetting>>,
          ({int grinderId, BrewMethod method})
        > {
  GrinderHistoryFamily._()
    : super(
        retry: null,
        name: r'grinderHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Saved settings on one grinder × method for every bean, newest first.

  GrinderHistoryProvider call({
    required int grinderId,
    required BrewMethod method,
  }) => GrinderHistoryProvider._(
    argument: (grinderId: grinderId, method: method),
    from: this,
  );

  @override
  String toString() => r'grinderHistoryProvider';
}
