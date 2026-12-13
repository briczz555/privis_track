import 'package:dio/dio.dart';

/// Sumber data pencarian global (`GET /search`).
abstract interface class IGlobalSearchRemoteDataSource {
  Future<Map<String, dynamic>> search(String query);
}

class GlobalSearchRemoteDataSource implements IGlobalSearchRemoteDataSource {
  GlobalSearchRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<Map<String, dynamic>> search(String query) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'search',
      queryParameters: {'q': query, 'limit': 5},
    );

    return response.data ?? const {};
  }
}
