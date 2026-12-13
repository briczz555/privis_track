import '../../../../core/constants/project_status.dart';
import '../../../meeting_calendar/domain/entities/meeting_mode.dart';
import '../../../meeting_calendar/domain/entities/meeting_status.dart';
import '../../../project_tracking/domain/entities/stage_document_type.dart';

/// Hasil pencarian global lintas proyek, meeting, dan dokumen.
class GlobalSearchResult {
  const GlobalSearchResult({
    required this.query,
    required this.projects,
    required this.meetings,
    required this.documents,
  });

  final String query;
  final List<SearchProjectHit> projects;
  final List<SearchMeetingHit> meetings;
  final List<SearchDocumentHit> documents;

  bool get isEmpty =>
      projects.isEmpty && meetings.isEmpty && documents.isEmpty;
}

class SearchProjectHit {
  const SearchProjectHit({
    required this.id,
    required this.code,
    required this.name,
    required this.status,
    required this.clientName,
  });

  final String id;
  final String code;
  final String name;
  final ProjectStatus status;
  final String clientName;
}

class SearchMeetingHit {
  const SearchMeetingHit({
    required this.id,
    required this.title,
    required this.startAt,
    required this.endAt,
    required this.mode,
    required this.status,
    this.projectCode,
    this.projectName,
  });

  final String id;
  final String title;
  final DateTime startAt;
  final DateTime endAt;
  final MeetingMode mode;
  final MeetingStatus status;
  final String? projectCode;
  final String? projectName;
}

class SearchDocumentHit {
  const SearchDocumentHit({
    required this.id,
    required this.name,
    required this.type,
    required this.stageNo,
    required this.projectCode,
    required this.projectName,
    required this.uploadedAt,
  });

  final String id;
  final String name;
  final StageDocumentType type;
  final int stageNo;
  final String projectCode;
  final String projectName;
  final DateTime uploadedAt;
}
