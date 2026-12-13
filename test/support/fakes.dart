import 'dart:typed_data';

import 'package:privis_track/core/constants/project_status.dart';
import 'package:privis_track/core/network/exceptions/network_exception.dart';
import 'package:privis_track/core/storage/cache_store.dart';
import 'package:privis_track/features/auth/domain/entities/auth_role.dart';
import 'package:privis_track/features/auth/domain/entities/auth_session_entity.dart';
import 'package:privis_track/features/audit_log/domain/entities/audit_log_page_entity.dart';
import 'package:privis_track/features/audit_log/domain/repositories/audit_log_repository.dart';
import 'package:privis_track/features/meeting_calendar/domain/entities/meeting_entity.dart';
import 'package:privis_track/features/meeting_calendar/domain/entities/meeting_input_entity.dart';
import 'package:privis_track/features/meeting_calendar/domain/entities/user_option_entity.dart';
import 'package:privis_track/features/meeting_calendar/domain/repositories/meeting_repository.dart';
import 'package:privis_track/features/auth/domain/repositories/auth_repository.dart';
import 'package:privis_track/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:privis_track/features/dashboard/domain/entities/project_entity.dart';
import 'package:privis_track/features/dashboard/domain/entities/project_list_entity.dart';
import 'package:privis_track/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:privis_track/features/global_search/domain/entities/global_search_result_entity.dart';
import 'package:privis_track/features/global_search/domain/repositories/global_search_repository.dart';
import 'package:privis_track/features/project_tracking/domain/entities/project_tracking_entity.dart';
import 'package:privis_track/features/project_tracking/domain/entities/stage_document_entity.dart';
import 'package:privis_track/features/project_tracking/domain/entities/stage_document_type.dart';
import 'package:privis_track/features/project_tracking/domain/repositories/project_tracking_repository.dart';
import 'package:privis_track/features/project_management/domain/entities/client_form_entity.dart';
import 'package:privis_track/features/project_management/domain/entities/client_option_entity.dart';
import 'package:privis_track/features/project_management/domain/repositories/project_management_repository.dart';
import 'package:privis_track/features/user_management/domain/entities/managed_user_entity.dart';
import 'package:privis_track/features/user_management/domain/repositories/user_management_repository.dart';

import 'fixtures.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    this.session,
    this.failLogin = false,
    this.loginErrorMessage = 'Email atau password salah.',
  });

  AuthSessionEntity? session;
  bool failLogin;
  final String loginErrorMessage;
  int loginCalls = 0;

  @override
  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  }) async {
    loginCalls += 1;
    if (failLogin) {
      throw UnauthorizedException(loginErrorMessage);
    }
    session ??= testSession;
    return session!;
  }

  @override
  Future<AuthSessionEntity> refresh(String refreshToken) async {
    final current = session;
    if (current == null) throw const UnauthorizedException();
    return current;
  }

  @override
  Future<AuthSessionEntity?> restoreSession() async => session;

  @override
  Future<AuthSessionEntity> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    session ??= testSession;
    return session!;
  }

  @override
  Future<void> logout() async {
    session = null;
  }
}

class FakeDashboardRepository implements DashboardRepository {
  FakeDashboardRepository({required this.dashboard, required this.projectList});

  final DashboardEntity dashboard;
  final ProjectListEntity projectList;
  int getProjectsCalls = 0;
  final List<int> requestedPages = [];
  String? lastProjectsSearch;
  int? lastProjectsLimit;

  @override
  Future<DashboardEntity> getDashboard() async => dashboard;

  @override
  Future<ProjectListEntity> getProjects({
    int page = 1,
    int limit = 100,
    ProjectStatus? status,
    String? search,
  }) async {
    getProjectsCalls += 1;
    requestedPages.add(page);
    lastProjectsSearch = search;
    lastProjectsLimit = limit;

    final query = search?.trim().toLowerCase() ?? '';
    final filtered = projectList.projects
        .where((project) => status == null || project.status == status)
        .where(
          (project) =>
              query.isEmpty ||
              project.name.toLowerCase().contains(query) ||
              project.code.toLowerCase().contains(query),
        )
        .toList(growable: false);
    final start = (page - 1) * limit;
    final pageItems = start >= filtered.length
        ? const <ProjectEntity>[]
        : filtered.skip(start).take(limit).toList(growable: false);

    return projectList.copyWith(
      projects: pageItems,
      page: page,
      limit: limit,
      total: filtered.length,
      totalPages: limit <= 0 ? 0 : (filtered.length / limit).ceil(),
    );
  }
}

class FakeProjectTrackingRepository implements ProjectTrackingRepository {
  FakeProjectTrackingRepository(this.project);

  final ProjectTrackingEntity project;
  int calls = 0;
  int prefetchCalls = 0;
  final List<String> prefetchedCodes = [];

  @override
  Future<ProjectTrackingEntity> getProject(String projectCode) async {
    calls += 1;
    return project;
  }

  @override
  Future<StageDocumentEntity> uploadDocument({
    required String projectCode,
    required int stageId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    return StageDocumentEntity(
      id: 'uploaded-doc',
      name: fileName,
      type: StageDocumentType.pdf,
      uploadedBy: 'Admin PriVis',
      uploadedAt: DateTime.now(),
    );
  }

  @override
  Future<Uint8List> downloadDocument(String documentId) async {
    return Uint8List.fromList([1, 2, 3]);
  }

  @override
  Future<void> deleteDocument(String documentId) async {}

  @override
  Future<void> prefetchProjects(List<String> projectCodes) async {
    prefetchCalls += 1;
    prefetchedCodes.addAll(projectCodes);
  }

  @override
  Future<void> updateStage({
    required String projectCode,
    required int stageId,
    required bool isCompleted,
  }) async {}

  @override
  Future<void> updateProjectStatus({
    required String projectCode,
    required ProjectStatus status,
  }) async {}
}

class FakeUserManagementRepository implements UserManagementRepository {
  FakeUserManagementRepository(List<ManagedUserEntity> users)
    : users = List.of(users);

  final List<ManagedUserEntity> users;
  int createCalls = 0;
  int updateCalls = 0;
  int resetCalls = 0;

  @override
  Future<List<ManagedUserEntity>> getUsers() async => List.unmodifiable(users);

  @override
  Future<ManagedUserEntity> createUser({
    required String name,
    required String email,
    required String password,
    required AuthRole role,
    String? division,
  }) async {
    createCalls += 1;
    final trimmedDivision = division?.trim();
    final user = ManagedUserEntity(
      id: 'user-new-$createCalls',
      name: name,
      email: email,
      role: role,
      division: (trimmedDivision == null || trimmedDivision.isEmpty)
          ? null
          : trimmedDivision,
      isActive: true,
      createdAt: DateTime.utc(2026, 11, 12),
    );
    users.add(user);
    return user;
  }

  @override
  Future<ManagedUserEntity> updateUser({
    required String id,
    required String name,
    required AuthRole role,
    String? division,
    required bool isActive,
  }) async {
    updateCalls += 1;
    final index = users.indexWhere((user) => user.id == id);
    final updated = users[index].copyWith(
      name: name,
      role: role,
      division: division,
      isActive: isActive,
    );
    users[index] = updated;
    return updated;
  }

  @override
  Future<void> resetPassword({
    required String id,
    required String newPassword,
  }) async {
    resetCalls += 1;
  }
}

class FakeProjectManagementRepository implements ProjectManagementRepository {
  FakeProjectManagementRepository({
    List<ClientOptionEntity>? clients,
    this.createdCode = 'PRJ-009',
  }) : clients = clients ?? const [];

  final List<ClientOptionEntity> clients;
  String createdCode;
  int createCalls = 0;
  int updateCalls = 0;
  String? lastClientSearch;
  int? lastClientLimit;
  String? lastCreatedName;
  ClientFormEntity? lastNewClient;
  String? lastClientId;
  String? lastUpdatedCode;
  String? lastUpdatedName;
  ClientFormEntity? lastUpdatedClient;

  @override
  Future<List<ClientOptionEntity>> getClients({
    String? search,
    int? limit,
  }) async {
    lastClientSearch = search;
    lastClientLimit = limit;

    final query = (search ?? '').trim().toLowerCase();
    final filtered = query.isEmpty
        ? clients
        : clients
              .where((client) => client.name.toLowerCase().contains(query))
              .toList(growable: false);

    return limit == null
        ? filtered
        : filtered.take(limit).toList(growable: false);
  }

  @override
  Future<String> createProject({
    required String name,
    DateTime? startDate,
    DateTime? dueDate,
    String? clientId,
    ClientFormEntity? newClient,
  }) async {
    createCalls += 1;
    lastCreatedName = name;
    lastClientId = clientId;
    lastNewClient = newClient;
    return createdCode;
  }

  @override
  Future<void> updateProject({
    required String code,
    required String name,
    DateTime? startDate,
    DateTime? dueDate,
    required ClientFormEntity client,
  }) async {
    updateCalls += 1;
    lastUpdatedCode = code;
    lastUpdatedName = name;
    lastUpdatedClient = client;
  }
}

class FakeGlobalSearchRepository implements GlobalSearchRepository {
  FakeGlobalSearchRepository({this.result});

  final GlobalSearchResult? result;
  final List<String> queries = [];

  @override
  Future<GlobalSearchResult> search(String query) async {
    queries.add(query);
    return result ??
        GlobalSearchResult(
          query: query,
          projects: const [],
          meetings: const [],
          documents: const [],
        );
  }
}

class FakeAuditLogRepository implements AuditLogRepository {
  FakeAuditLogRepository(this.page);

  final AuditLogPageEntity page;
  int calls = 0;

  @override
  Future<AuditLogPageEntity> getAuditLogs({
    int page = 1,
    int limit = 30,
  }) async {
    calls += 1;
    return this.page;
  }
}

class FakeMeetingRepository implements MeetingRepository {
  FakeMeetingRepository({required this.meetings, this.userOptions = const []});

  final List<MeetingEntity> meetings;
  final List<UserOptionEntity> userOptions;
  int getCalls = 0;
  int createCalls = 0;
  int updateCalls = 0;
  int cancelCalls = 0;
  int generateMomCalls = 0;
  int downloadMomCalls = 0;
  MeetingInputEntity? lastInput;
  String? lastUpdatedId;

  @override
  Future<List<MeetingEntity>> getMeetings({
    required DateTime from,
    required DateTime to,
    required String scope,
    String? projectCode,
  }) async {
    getCalls += 1;
    return meetings;
  }

  @override
  Future<MeetingEntity> getMeeting(String id) async {
    return meetings.firstWhere((meeting) => meeting.id == id);
  }

  @override
  Future<MeetingEntity> createMeeting(MeetingInputEntity input) async {
    createCalls += 1;
    lastInput = input;
    return meetings.first;
  }

  @override
  Future<MeetingEntity> updateMeeting(
    String id,
    MeetingInputEntity input,
  ) async {
    updateCalls += 1;
    lastUpdatedId = id;
    lastInput = input;
    return meetings.first;
  }

  @override
  Future<MeetingEntity> cancelMeeting(String id) async {
    cancelCalls += 1;
    return meetings.first;
  }

  @override
  Future<MeetingEntity> generateMom(String id) async {
    generateMomCalls += 1;
    return meetings.firstWhere((meeting) => meeting.id == id);
  }

  @override
  Future<Uint8List> downloadMom(String id) async {
    downloadMomCalls += 1;
    return Uint8List.fromList(const []);
  }

  @override
  Future<List<UserOptionEntity>> getUserOptions() async => userOptions;
}

class MemorySnapshotCache implements SnapshotCache {
  final Map<String, CachedSnapshot> snapshots = {};
  int writeCalls = 0;
  int clearCalls = 0;

  @override
  Future<CachedSnapshot?> read(String key) async => snapshots[key];

  @override
  Future<void> write({
    required String key,
    required String payload,
    DateTime? updatedAt,
  }) async {
    writeCalls += 1;
    snapshots[key] = CachedSnapshot(
      payload: payload,
      updatedAt: updatedAt ?? DateTime.utc(2026, 11, 12, 8),
    );
  }

  @override
  Future<void> clear() async {
    clearCalls += 1;
    snapshots.clear();
  }
}
