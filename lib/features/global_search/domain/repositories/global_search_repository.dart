import '../entities/global_search_result_entity.dart';

abstract interface class GlobalSearchRepository {
  Future<GlobalSearchResult> search(String query);
}
