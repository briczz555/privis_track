// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'global_search_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(globalSearchRepository)
final globalSearchRepositoryProvider = GlobalSearchRepositoryProvider._();

final class GlobalSearchRepositoryProvider
    extends
        $FunctionalProvider<
          GlobalSearchRepository,
          GlobalSearchRepository,
          GlobalSearchRepository
        >
    with $Provider<GlobalSearchRepository> {
  GlobalSearchRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'globalSearchRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$globalSearchRepositoryHash();

  @$internal
  @override
  $ProviderElement<GlobalSearchRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GlobalSearchRepository create(Ref ref) {
    return globalSearchRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GlobalSearchRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GlobalSearchRepository>(value),
    );
  }
}

String _$globalSearchRepositoryHash() =>
    r'90e28993322203b79fd123d9d77eff5a4520c997';

@ProviderFor(searchGlobalUsecase)
final searchGlobalUsecaseProvider = SearchGlobalUsecaseProvider._();

final class SearchGlobalUsecaseProvider
    extends
        $FunctionalProvider<
          SearchGlobalUsecase,
          SearchGlobalUsecase,
          SearchGlobalUsecase
        >
    with $Provider<SearchGlobalUsecase> {
  SearchGlobalUsecaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchGlobalUsecaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchGlobalUsecaseHash();

  @$internal
  @override
  $ProviderElement<SearchGlobalUsecase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SearchGlobalUsecase create(Ref ref) {
    return searchGlobalUsecase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchGlobalUsecase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchGlobalUsecase>(value),
    );
  }
}

String _$searchGlobalUsecaseHash() =>
    r'1d56cbcad5cb8d01ed39e815550aed95d5d5c6e7';

@ProviderFor(globalSearch)
final globalSearchProvider = GlobalSearchFamily._();

final class GlobalSearchProvider
    extends
        $FunctionalProvider<
          AsyncValue<GlobalSearchResult>,
          GlobalSearchResult,
          FutureOr<GlobalSearchResult>
        >
    with
        $FutureModifier<GlobalSearchResult>,
        $FutureProvider<GlobalSearchResult> {
  GlobalSearchProvider._({
    required GlobalSearchFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'globalSearchProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$globalSearchHash();

  @override
  String toString() {
    return r'globalSearchProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<GlobalSearchResult> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<GlobalSearchResult> create(Ref ref) {
    final argument = this.argument as String;
    return globalSearch(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GlobalSearchProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$globalSearchHash() => r'0a556bef58303f5f49213cf8f15a1b1112864670';

final class GlobalSearchFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<GlobalSearchResult>, String> {
  GlobalSearchFamily._()
    : super(
        retry: null,
        name: r'globalSearchProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GlobalSearchProvider call(String query) =>
      GlobalSearchProvider._(argument: query, from: this);

  @override
  String toString() => r'globalSearchProvider';
}
