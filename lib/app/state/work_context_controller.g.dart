// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work_context_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The context loaded at start-up; `main()` overrides it.

@ProviderFor(initialWorkContext)
final initialWorkContextProvider = InitialWorkContextProvider._();

/// The context loaded at start-up; `main()` overrides it.

final class InitialWorkContextProvider
    extends $FunctionalProvider<WorkContext, WorkContext, WorkContext>
    with $Provider<WorkContext> {
  /// The context loaded at start-up; `main()` overrides it.
  InitialWorkContextProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'initialWorkContextProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$initialWorkContextHash();

  @$internal
  @override
  $ProviderElement<WorkContext> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WorkContext create(Ref ref) {
    return initialWorkContext(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkContext value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkContext>(value),
    );
  }
}

String _$initialWorkContextHash() =>
    r'8d2b0352060b5607573a82f394d1b3a479eebc1e';

/// The shared bean / grinder / method selection. Every change is persisted.

@ProviderFor(WorkContextController)
final workContextControllerProvider = WorkContextControllerProvider._();

/// The shared bean / grinder / method selection. Every change is persisted.
final class WorkContextControllerProvider
    extends $NotifierProvider<WorkContextController, WorkContext> {
  /// The shared bean / grinder / method selection. Every change is persisted.
  WorkContextControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workContextControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workContextControllerHash();

  @$internal
  @override
  WorkContextController create() => WorkContextController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkContext value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkContext>(value),
    );
  }
}

String _$workContextControllerHash() =>
    r'3c4f90f2f7b34eced69a7f46782cba83d34ab0ac';

/// The shared bean / grinder / method selection. Every change is persisted.

abstract class _$WorkContextController extends $Notifier<WorkContext> {
  WorkContext build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<WorkContext, WorkContext>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WorkContext, WorkContext>,
              WorkContext,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
