// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'filter_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The filter brew being prepared for a bean (`null` = without beans).
/// Kept alive, so the recipe and a running guide survive leaving Brew; the
/// guide's time comes from its start, so it stays right in the background.
///
/// Starts from the bean's last filter brew, or the V60 template for the
/// bean's roast (CLAUDE.md §6.2), until the user edits or picks a recipe.

@ProviderFor(FilterController)
final filterControllerProvider = FilterControllerFamily._();

/// The filter brew being prepared for a bean (`null` = without beans).
/// Kept alive, so the recipe and a running guide survive leaving Brew; the
/// guide's time comes from its start, so it stays right in the background.
///
/// Starts from the bean's last filter brew, or the V60 template for the
/// bean's roast (CLAUDE.md §6.2), until the user edits or picks a recipe.
final class FilterControllerProvider
    extends $NotifierProvider<FilterController, FilterDraft> {
  /// The filter brew being prepared for a bean (`null` = without beans).
  /// Kept alive, so the recipe and a running guide survive leaving Brew; the
  /// guide's time comes from its start, so it stays right in the background.
  ///
  /// Starts from the bean's last filter brew, or the V60 template for the
  /// bean's roast (CLAUDE.md §6.2), until the user edits or picks a recipe.
  FilterControllerProvider._({
    required FilterControllerFamily super.from,
    required int? super.argument,
  }) : super(
         retry: null,
         name: r'filterControllerProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$filterControllerHash();

  @override
  String toString() {
    return r'filterControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  FilterController create() => FilterController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FilterDraft value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FilterDraft>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FilterControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$filterControllerHash() => r'df44bada0557e0864823aee29a9776d0019df8c3';

/// The filter brew being prepared for a bean (`null` = without beans).
/// Kept alive, so the recipe and a running guide survive leaving Brew; the
/// guide's time comes from its start, so it stays right in the background.
///
/// Starts from the bean's last filter brew, or the V60 template for the
/// bean's roast (CLAUDE.md §6.2), until the user edits or picks a recipe.

final class FilterControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          FilterController,
          FilterDraft,
          FilterDraft,
          FilterDraft,
          int?
        > {
  FilterControllerFamily._()
    : super(
        retry: null,
        name: r'filterControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The filter brew being prepared for a bean (`null` = without beans).
  /// Kept alive, so the recipe and a running guide survive leaving Brew; the
  /// guide's time comes from its start, so it stays right in the background.
  ///
  /// Starts from the bean's last filter brew, or the V60 template for the
  /// bean's roast (CLAUDE.md §6.2), until the user edits or picks a recipe.

  FilterControllerProvider call(int? beanId) =>
      FilterControllerProvider._(argument: beanId, from: this);

  @override
  String toString() => r'filterControllerProvider';
}

/// The filter brew being prepared for a bean (`null` = without beans).
/// Kept alive, so the recipe and a running guide survive leaving Brew; the
/// guide's time comes from its start, so it stays right in the background.
///
/// Starts from the bean's last filter brew, or the V60 template for the
/// bean's roast (CLAUDE.md §6.2), until the user edits or picks a recipe.

abstract class _$FilterController extends $Notifier<FilterDraft> {
  late final _$args = ref.$arg as int?;
  int? get beanId => _$args;

  FilterDraft build(int? beanId);
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<FilterDraft, FilterDraft>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FilterDraft, FilterDraft>,
              FilterDraft,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(_$args));
  }
}
