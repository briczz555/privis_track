import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/project_status_style.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/error_message.dart';
import '../../../../core/utils/wib_time.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../project_tracking/domain/entities/stage_document_type.dart';
import '../../domain/entities/global_search_result_entity.dart';
import '../providers/global_search_provider.dart';

/// Pencarian global: proyek, meeting, dan dokumen.
class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  static const _minQueryLength = 2;
  static const _debounceDuration = Duration(milliseconds: 350);

  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {}); // tombol clear mengikuti isi kolom
    _debounce?.cancel();

    final trimmed = value.trim();
    if (trimmed.length < _minQueryLength) {
      setState(() => _query = '');
      return;
    }

    _debounce = Timer(_debounceDuration, () {
      if (!mounted) return;
      setState(() => _query = trimmed);
    });
  }

  void _clear() {
    _controller.clear();
    _onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cari')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onChanged: _onChanged,
                    decoration: InputDecoration(
                      hintText: 'Cari proyek, meeting, atau dokumen...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _controller.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Hapus pencarian',
                              onPressed: _clear,
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                ),
                Expanded(child: _buildBody()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_query.isEmpty) return const _SearchHint();

    final results = ref.watch(globalSearchProvider(_query));

    return results.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => AppErrorState(
        title: 'Gagal mencari',
        message: readableErrorMessage(error),
        onRetry: () => ref.invalidate(globalSearchProvider(_query)),
      ),
      data: (result) {
        if (result.isEmpty) {
          return _EmptyResult(query: result.query);
        }

        return ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            _section<SearchProjectHit>(
              title: 'Proyek',
              items: result.projects,
              builder: _projectTile,
            ),
            _section<SearchMeetingHit>(
              title: 'Meeting',
              items: result.meetings,
              builder: _meetingTile,
            ),
            _section<SearchDocumentHit>(
              title: 'Dokumen',
              items: result.documents,
              builder: _documentTile,
            ),
          ],
        );
      },
    );
  }

  Widget _section<T>({
    required String title,
    required List<T> items,
    required Widget Function(T item) builder,
  }) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: SectionHeader(
            title: title,
            trailing: '${items.length} hasil',
          ),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            children: [
              for (var index = 0; index < items.length; index++) ...[
                if (index > 0) const Divider(height: 1),
                builder(items[index]),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _projectTile(SearchProjectHit hit) {
    return ListTile(
      leading: Icon(
        Icons.folder_outlined,
        color: hit.status.color,
      ),
      title: Text(
        '${hit.code} · ${hit.name}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${hit.clientName} · ${hit.status.label}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: () => context.pushNamed(
        AppRoutes.projectTracking,
        pathParameters: {'projectCode': hit.code},
      ),
    );
  }

  Widget _meetingTile(SearchMeetingHit hit) {
    final start = toWib(hit.startAt);
    final end = toWib(hit.endAt);
    final parts = <String>[
      '${formatShortDate(start)} · ${_time(start)}–${_time(end)} WIB',
      if (hit.projectCode != null) hit.projectCode!,
      if (hit.status.name == 'cancelled') 'Dibatalkan',
    ];

    return ListTile(
      leading: Icon(
        hit.mode.name == 'online'
            ? Icons.videocam_outlined
            : Icons.location_on_outlined,
        color: AppColors.info,
      ),
      title: Text(hit.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        parts.join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: () => context.pushNamed(
        AppRoutes.meetingDetail,
        pathParameters: {'meetingId': hit.id},
      ),
    );
  }

  Widget _documentTile(SearchDocumentHit hit) {
    return ListTile(
      leading: Icon(_documentIcon(hit.type), color: AppColors.primary),
      title: Text(hit.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${hit.projectCode} · ${hit.projectName} · Tahap ${hit.stageNo}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: () => context.pushNamed(
        AppRoutes.projectTracking,
        pathParameters: {'projectCode': hit.projectCode},
      ),
    );
  }

  IconData _documentIcon(StageDocumentType type) => switch (type) {
    StageDocumentType.pdf => Icons.picture_as_pdf_outlined,
    StageDocumentType.spreadsheet => Icons.table_chart_outlined,
    StageDocumentType.image => Icons.image_outlined,
    StageDocumentType.design => Icons.draw_outlined,
    StageDocumentType.document => Icons.description_outlined,
    StageDocumentType.other => Icons.insert_drive_file_outlined,
  };
}

String _time(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:'
    '${date.minute.toString().padLeft(2, '0')}';

class _SearchHint extends StatelessWidget {
  const _SearchHint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.55);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.manage_search_rounded, size: 40, color: muted),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Cari proyek, meeting, atau dokumen',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Minimal 2 karakter. Di desktop bisa dibuka dengan Ctrl+K.',
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyResult extends StatelessWidget {
  const _EmptyResult({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.55);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 40, color: muted),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Tidak ada hasil untuk "$query"',
              style: theme.textTheme.titleSmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
