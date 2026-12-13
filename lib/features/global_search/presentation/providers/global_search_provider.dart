// ignore: unnecessary_import
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/datasources/global_search_remote_data_source.dart';
import '../../data/repositories/global_search_repository_impl.dart';
import '../../domain/entities/global_search_result_entity.dart';
import '../../domain/repositories/global_search_repository.dart';
import '../../domain/usecases/search_global_usecase.dart';

part 'global_search_provider.g.dart';

@riverpod
GlobalSearchRepository globalSearchRepository(Ref ref) {
  return GlobalSearchRepositoryImpl(
    GlobalSearchRemoteDataSource(ref.watch(dioProvider)),
  );
}

@riverpod
SearchGlobalUsecase searchGlobalUsecase(Ref ref) {
  return SearchGlobalUsecase(ref.watch(globalSearchRepositoryProvider));
}

@riverpod
Future<GlobalSearchResult> globalSearch(Ref ref, String query) {
  return ref.watch(searchGlobalUsecaseProvider).call(query);
}
