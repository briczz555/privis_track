import '../entities/global_search_result_entity.dart';
import '../repositories/global_search_repository.dart';

class SearchGlobalUsecase {
  const SearchGlobalUsecase(this._repository);

  final GlobalSearchRepository _repository;

  Future<GlobalSearchResult> call(String query) => _repository.search(query);
}
