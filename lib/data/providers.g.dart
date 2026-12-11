// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's single database. Tests override it with an in-memory one.

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

/// The app's single database. Tests override it with an in-memory one.

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  /// The app's single database. Tests override it with an in-memory one.
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'365ef3f215d780c29a21b6328f0b547a8363c6a6';

@ProviderFor(beanRepository)
final beanRepositoryProvider = BeanRepositoryProvider._();

final class BeanRepositoryProvider
    extends $FunctionalProvider<BeanRepository, BeanRepository, BeanRepository>
    with $Provider<BeanRepository> {
  BeanRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'beanRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$beanRepositoryHash();

  @$internal
  @override
  $ProviderElement<BeanRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BeanRepository create(Ref ref) {
    return beanRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BeanRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BeanRepository>(value),
    );
  }
}

String _$beanRepositoryHash() => r'c5e35198fb3b0f19f52e55ee1c32602e5d4bcd4f';

@ProviderFor(grinderRepository)
final grinderRepositoryProvider = GrinderRepositoryProvider._();

final class GrinderRepositoryProvider
    extends
        $FunctionalProvider<
          GrinderRepository,
          GrinderRepository,
          GrinderRepository
        >
    with $Provider<GrinderRepository> {
  GrinderRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'grinderRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$grinderRepositoryHash();

  @$internal
  @override
  $ProviderElement<GrinderRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GrinderRepository create(Ref ref) {
    return grinderRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GrinderRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GrinderRepository>(value),
    );
  }
}

String _$grinderRepositoryHash() => r'50ac8d54f490757f8a6ed2aedce1cfd0cd9f1f3a';

@ProviderFor(grindSettingRepository)
final grindSettingRepositoryProvider = GrindSettingRepositoryProvider._();

final class GrindSettingRepositoryProvider
    extends
        $FunctionalProvider<
          GrindSettingRepository,
          GrindSettingRepository,
          GrindSettingRepository
        >
    with $Provider<GrindSettingRepository> {
  GrindSettingRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'grindSettingRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$grindSettingRepositoryHash();

  @$internal
  @override
  $ProviderElement<GrindSettingRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GrindSettingRepository create(Ref ref) {
    return grindSettingRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GrindSettingRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GrindSettingRepository>(value),
    );
  }
}

String _$grindSettingRepositoryHash() =>
    r'3afc32a1cf77869d961878eacbc70792f71809f0';

@ProviderFor(brewRepository)
final brewRepositoryProvider = BrewRepositoryProvider._();

final class BrewRepositoryProvider
    extends $FunctionalProvider<BrewRepository, BrewRepository, BrewRepository>
    with $Provider<BrewRepository> {
  BrewRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'brewRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$brewRepositoryHash();

  @$internal
  @override
  $ProviderElement<BrewRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BrewRepository create(Ref ref) {
    return brewRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BrewRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BrewRepository>(value),
    );
  }
}

String _$brewRepositoryHash() => r'386de056fd1cd6cb4dcd00b6b66dbf592ca62565';

@ProviderFor(tasteRepository)
final tasteRepositoryProvider = TasteRepositoryProvider._();

final class TasteRepositoryProvider
    extends
        $FunctionalProvider<TasteRepository, TasteRepository, TasteRepository>
    with $Provider<TasteRepository> {
  TasteRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tasteRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tasteRepositoryHash();

  @$internal
  @override
  $ProviderElement<TasteRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TasteRepository create(Ref ref) {
    return tasteRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TasteRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TasteRepository>(value),
    );
  }
}

String _$tasteRepositoryHash() => r'a2f3fdbd125d7484af732cc757c28725835ab739';

@ProviderFor(recipeRepository)
final recipeRepositoryProvider = RecipeRepositoryProvider._();

final class RecipeRepositoryProvider
    extends
        $FunctionalProvider<
          RecipeRepository,
          RecipeRepository,
          RecipeRepository
        >
    with $Provider<RecipeRepository> {
  RecipeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeRepositoryHash();

  @$internal
  @override
  $ProviderElement<RecipeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RecipeRepository create(Ref ref) {
    return recipeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeRepository>(value),
    );
  }
}

String _$recipeRepositoryHash() => r'bf804706006f4fff734de390bf228dcff9c84af0';

/// The filter recipe library, most used first.

@ProviderFor(savedRecipes)
final savedRecipesProvider = SavedRecipesProvider._();

/// The filter recipe library, most used first.

final class SavedRecipesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SavedRecipe>>,
          List<SavedRecipe>,
          Stream<List<SavedRecipe>>
        >
    with
        $FutureModifier<List<SavedRecipe>>,
        $StreamProvider<List<SavedRecipe>> {
  /// The filter recipe library, most used first.
  SavedRecipesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'savedRecipesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$savedRecipesHash();

  @$internal
  @override
  $StreamProviderElement<List<SavedRecipe>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<SavedRecipe>> create(Ref ref) {
    return savedRecipes(ref);
  }
}

String _$savedRecipesHash() => r'6d0350c7b8f46925c4e99b576bdecc4749a01eba';

@ProviderFor(brewNoteRepository)
final brewNoteRepositoryProvider = BrewNoteRepositoryProvider._();

final class BrewNoteRepositoryProvider
    extends
        $FunctionalProvider<
          BrewNoteRepository,
          BrewNoteRepository,
          BrewNoteRepository
        >
    with $Provider<BrewNoteRepository> {
  BrewNoteRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'brewNoteRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$brewNoteRepositoryHash();

  @$internal
  @override
  $ProviderElement<BrewNoteRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  BrewNoteRepository create(Ref ref) {
    return brewNoteRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BrewNoteRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BrewNoteRepository>(value),
    );
  }
}

String _$brewNoteRepositoryHash() =>
    r'afdbd97281b2c77198e043411336288c895a1fde';

/// The note for the next brew of this bean × method (or of brews without
/// a bean); `null` without a note.

@ProviderFor(brewNote)
final brewNoteProvider = BrewNoteFamily._();

/// The note for the next brew of this bean × method (or of brews without
/// a bean); `null` without a note.

final class BrewNoteProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, Stream<String?>>
    with $FutureModifier<String?>, $StreamProvider<String?> {
  /// The note for the next brew of this bean × method (or of brews without
  /// a bean); `null` without a note.
  BrewNoteProvider._({
    required BrewNoteFamily super.from,
    required ({int? beanId, BrewMethod method}) super.argument,
  }) : super(
         retry: null,
         name: r'brewNoteProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$brewNoteHash();

  @override
  String toString() {
    return r'brewNoteProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<String?> create(Ref ref) {
    final argument = this.argument as ({int? beanId, BrewMethod method});
    return brewNote(ref, beanId: argument.beanId, method: argument.method);
  }

  @override
  bool operator ==(Object other) {
    return other is BrewNoteProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$brewNoteHash() => r'5b91e8918eb8f24e2c10cc6800b9627799d6abcd';

/// The note for the next brew of this bean × method (or of brews without
/// a bean); `null` without a note.

final class BrewNoteFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<String?>,
          ({int? beanId, BrewMethod method})
        > {
  BrewNoteFamily._()
    : super(
        retry: null,
        name: r'brewNoteProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The note for the next brew of this bean × method (or of brews without
  /// a bean); `null` without a note.

  BrewNoteProvider call({required int? beanId, required BrewMethod method}) =>
      BrewNoteProvider._(
        argument: (beanId: beanId, method: method),
        from: this,
      );

  @override
  String toString() => r'brewNoteProvider';
}

@ProviderFor(espressoPlanRepository)
final espressoPlanRepositoryProvider = EspressoPlanRepositoryProvider._();

final class EspressoPlanRepositoryProvider
    extends
        $FunctionalProvider<
          EspressoPlanRepository,
          EspressoPlanRepository,
          EspressoPlanRepository
        >
    with $Provider<EspressoPlanRepository> {
  EspressoPlanRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'espressoPlanRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$espressoPlanRepositoryHash();

  @$internal
  @override
  $ProviderElement<EspressoPlanRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  EspressoPlanRepository create(Ref ref) {
    return espressoPlanRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EspressoPlanRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EspressoPlanRepository>(value),
    );
  }
}

String _$espressoPlanRepositoryHash() =>
    r'8b999d0d820ef7ab77a9cdfcb9bf90e09db5ebf1';

/// The espresso recipe remembered for a bean (`null` = without beans).

@ProviderFor(espressoPlan)
final espressoPlanProvider = EspressoPlanFamily._();

/// The espresso recipe remembered for a bean (`null` = without beans).

final class EspressoPlanProvider
    extends
        $FunctionalProvider<
          AsyncValue<EspressoPlan?>,
          EspressoPlan?,
          Stream<EspressoPlan?>
        >
    with $FutureModifier<EspressoPlan?>, $StreamProvider<EspressoPlan?> {
  /// The espresso recipe remembered for a bean (`null` = without beans).
  EspressoPlanProvider._({
    required EspressoPlanFamily super.from,
    required int? super.argument,
  }) : super(
         retry: null,
         name: r'espressoPlanProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$espressoPlanHash();

  @override
  String toString() {
    return r'espressoPlanProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<EspressoPlan?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<EspressoPlan?> create(Ref ref) {
    final argument = this.argument as int?;
    return espressoPlan(ref, beanId: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is EspressoPlanProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$espressoPlanHash() => r'a38141295b028a4f015d6a68a36e22a0830cf597';

/// The espresso recipe remembered for a bean (`null` = without beans).

final class EspressoPlanFamily extends $Family
    with $FunctionalFamilyOverride<Stream<EspressoPlan?>, int?> {
  EspressoPlanFamily._()
    : super(
        retry: null,
        name: r'espressoPlanProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The espresso recipe remembered for a bean (`null` = without beans).

  EspressoPlanProvider call({required int? beanId}) =>
      EspressoPlanProvider._(argument: beanId, from: this);

  @override
  String toString() => r'espressoPlanProvider';
}

@ProviderFor(filterPlanRepository)
final filterPlanRepositoryProvider = FilterPlanRepositoryProvider._();

final class FilterPlanRepositoryProvider
    extends
        $FunctionalProvider<
          FilterPlanRepository,
          FilterPlanRepository,
          FilterPlanRepository
        >
    with $Provider<FilterPlanRepository> {
  FilterPlanRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filterPlanRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filterPlanRepositoryHash();

  @$internal
  @override
  $ProviderElement<FilterPlanRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FilterPlanRepository create(Ref ref) {
    return filterPlanRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FilterPlanRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FilterPlanRepository>(value),
    );
  }
}

String _$filterPlanRepositoryHash() =>
    r'b2474f891102eb6883bebefaf002ea476eebe19b';

/// The bean's own coffee and water per library recipe id.

@ProviderFor(filterPlans)
final filterPlansProvider = FilterPlansFamily._();

/// The bean's own coffee and water per library recipe id.

final class FilterPlansProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<int, FilterPlan>>,
          Map<int, FilterPlan>,
          Stream<Map<int, FilterPlan>>
        >
    with
        $FutureModifier<Map<int, FilterPlan>>,
        $StreamProvider<Map<int, FilterPlan>> {
  /// The bean's own coffee and water per library recipe id.
  FilterPlansProvider._({
    required FilterPlansFamily super.from,
    required int? super.argument,
  }) : super(
         retry: null,
         name: r'filterPlansProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$filterPlansHash();

  @override
  String toString() {
    return r'filterPlansProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Map<int, FilterPlan>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<int, FilterPlan>> create(Ref ref) {
    final argument = this.argument as int?;
    return filterPlans(ref, beanId: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FilterPlansProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$filterPlansHash() => r'f03b225030b45832477b6fee249593f6cecd9917';

/// The bean's own coffee and water per library recipe id.

final class FilterPlansFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Map<int, FilterPlan>>, int?> {
  FilterPlansFamily._()
    : super(
        retry: null,
        name: r'filterPlansProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The bean's own coffee and water per library recipe id.

  FilterPlansProvider call({required int? beanId}) =>
      FilterPlansProvider._(argument: beanId, from: this);

  @override
  String toString() => r'filterPlansProvider';
}

@ProviderFor(settingsRepository)
final settingsRepositoryProvider = SettingsRepositoryProvider._();

final class SettingsRepositoryProvider
    extends
        $FunctionalProvider<
          SettingsRepository,
          SettingsRepository,
          SettingsRepository
        >
    with $Provider<SettingsRepository> {
  SettingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsRepositoryHash();

  @$internal
  @override
  $ProviderElement<SettingsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SettingsRepository create(Ref ref) {
    return settingsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SettingsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SettingsRepository>(value),
    );
  }
}

String _$settingsRepositoryHash() =>
    r'0eda22c9c7a5e68c8661bf58b528d73264ef9a19';

/// All beans, newest first.

@ProviderFor(beans)
final beansProvider = BeansProvider._();

/// All beans, newest first.

final class BeansProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Bean>>,
          List<Bean>,
          Stream<List<Bean>>
        >
    with $FutureModifier<List<Bean>>, $StreamProvider<List<Bean>> {
  /// All beans, newest first.
  BeansProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'beansProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$beansHash();

  @$internal
  @override
  $StreamProviderElement<List<Bean>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Bean>> create(Ref ref) {
    return beans(ref);
  }
}

String _$beansHash() => r'e6c8df8f0625b5b3e721997e6f26f0ff04bae655';

/// All grinders in the order they were added.

@ProviderFor(grinders)
final grindersProvider = GrindersProvider._();

/// All grinders in the order they were added.

final class GrindersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Grinder>>,
          List<Grinder>,
          Stream<List<Grinder>>
        >
    with $FutureModifier<List<Grinder>>, $StreamProvider<List<Grinder>> {
  /// All grinders in the order they were added.
  GrindersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'grindersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$grindersHash();

  @$internal
  @override
  $StreamProviderElement<List<Grinder>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Grinder>> create(Ref ref) {
    return grinders(ref);
  }
}

String _$grindersHash() => r'bd4abe648e3a33046b4224e1dabd2cb8ecaf4565';

/// A bean's square label photo (JPEG bytes), `null` without one.

@ProviderFor(beanPhoto)
final beanPhotoProvider = BeanPhotoFamily._();

/// A bean's square label photo (JPEG bytes), `null` without one.

final class BeanPhotoProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List?>,
          Uint8List?,
          Stream<Uint8List?>
        >
    with $FutureModifier<Uint8List?>, $StreamProvider<Uint8List?> {
  /// A bean's square label photo (JPEG bytes), `null` without one.
  BeanPhotoProvider._({
    required BeanPhotoFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'beanPhotoProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$beanPhotoHash();

  @override
  String toString() {
    return r'beanPhotoProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Uint8List?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Uint8List?> create(Ref ref) {
    final argument = this.argument as int;
    return beanPhoto(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BeanPhotoProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$beanPhotoHash() => r'ba3a808284720c5b256aae36aae423a96d287e5d';

/// A bean's square label photo (JPEG bytes), `null` without one.

final class BeanPhotoFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Uint8List?>, int> {
  BeanPhotoFamily._()
    : super(
        retry: null,
        name: r'beanPhotoProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A bean's square label photo (JPEG bytes), `null` without one.

  BeanPhotoProvider call(int beanId) =>
      BeanPhotoProvider._(argument: beanId, from: this);

  @override
  String toString() => r'beanPhotoProvider';
}
