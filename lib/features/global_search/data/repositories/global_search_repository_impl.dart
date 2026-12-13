import 'package:dio/dio.dart';

import '../../../../core/constants/project_status.dart';
import '../../../../core/network/exceptions/network_exception.dart';
import '../../../meeting_calendar/domain/entities/meeting_mode.dart';
import '../../../meeting_calendar/domain/entities/meeting_status.dart';
import '../../../project_tracking/domain/entities/stage_document_type.dart';
import '../../domain/entities/global_search_result_entity.dart';
import '../../domain/repositories/global_search_repository.dart';
import '../datasources/global_search_remote_data_source.dart';

class GlobalSearchRepositoryImpl implements GlobalSearchRepository {
  GlobalSearchRepositoryImpl(this._remote);

  final IGlobalSearchRemoteDataSource _remote;

  @override
  Future<GlobalSearchResult> search(String query) async {
    try {
      return _fromJson(await _remote.search(query));
    } on DioException catch (error) {
      throw mapDioException(error);
    } catch (_) {
      throw const UnknownNetworkException('Respons server tidak sesuai.');
    }
  }

  GlobalSearchResult _fromJson(Map<String, dynamic> json) {
    return GlobalSearchResult(
      query: json['query'] as String? ?? '',
      projects: _maps(json['projects']).map((map) {
        return SearchProjectHit(
          id: map['id'] as String,
          code: map['code'] as String,
          name: map['name'] as String,
          status: projectStatusFromApi(map['status'] as String? ?? ''),
          clientName: map['client_name'] as String? ?? '-',
        );
      }).toList(growable: false),
      meetings: _maps(json['meetings']).map((map) {
        return SearchMeetingHit(
          id: map['id'] as String,
          title: map['title'] as String,
          startAt: DateTime.parse(map['start_at'] as String),
          endAt: DateTime.parse(map['end_at'] as String),
          mode: meetingModeFromApi(map['mode'] as String? ?? ''),
          status: meetingStatusFromApi(map['status'] as String? ?? ''),
          projectCode: map['project_code'] as String?,
          projectName: map['project_name'] as String?,
        );
      }).toList(growable: false),
      documents: _maps(json['documents']).map((map) {
        final type = map['type'] as String? ?? '';
        return SearchDocumentHit(
          id: map['id'] as String,
          name: map['name'] as String,
          type: StageDocumentType.values.firstWhere(
            (value) => value.name == type,
            orElse: () => StageDocumentType.other,
          ),
          stageNo: (map['stage_no'] as num).toInt(),
          projectCode: map['project_code'] as String,
          projectName: map['project_name'] as String,
          uploadedAt: DateTime.parse(map['uploaded_at'] as String),
        );
      }).toList(growable: false),
    );
  }

  Iterable<Map<String, dynamic>> _maps(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item));
  }
}
