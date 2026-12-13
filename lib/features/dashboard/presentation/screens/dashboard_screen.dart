import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/routes.dart';
import '../../../../core/network/exceptions/network_exception.dart';
import '../../../../core/theme/app_breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/error_message.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_loading_state.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/domain/entities/auth_role.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../meeting_calendar/presentation/providers/meeting_provider.dart';
import '../../../project_management/presentation/project_form_launcher.dart';
import '../../domain/entities/dashboard_entity.dart';
import '../../domain/entities/project_entity.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/activity_feed_tile.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/portfolio_card.dart';
import '../widgets/project_card.dart';
import '../widgets/today_meetings_section.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    // Jadwal meeting punya provider sendiri; ikut segarkan saat pull-to-refresh.
    ref.invalidate(meetingsProvider);
    await ref.read(dashboardProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    final data = dashboard.value;
    final role = ref.watch(authControllerProvider).value?.user.role;
    final canManage = role == AuthRole.admin || role == AuthRole.pm;

    // Saat refresh gagal, data lama tetap ditampilkan — beri tahu user lewat
    // SnackBar supaya kegagalan tidak terlihat seperti data terbaru.
    ref.listen(dashboardProvider, (previous, next) {
      if (next.hasValue && next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(readableErrorMessage(next.error!))),
        );
      }
    });

    return Scaffold(
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => startCreateProject(context, ref),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Proyek Baru'),
            )
          : null,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= AppBreakpoints.expanded;

            return switch (data) {
              final data? => RefreshIndicator(
                onRefresh: () => _refresh(ref),
                child: _DashboardContent(
                  dashboard: data,
                  isWide: isWide,
                  maxWidth: constraints.maxWidth,
                ),
              ),
              _ when dashboard.hasError => AppErrorState(
                title: isOfflineError(dashboard.error)
                    ? 'Tidak ada koneksi'
                    : 'Gagal memuat dashboard',
                message: isOfflineError(dashboard.error)
                    ? 'Belum ada data luring untuk dashboard. '
                          'Sambungkan internet lalu muat ulang.'
                    : readableErrorMessage(dashboard.error!),
                onRetry: () => _refresh(ref),
              ),
              _ => const AppLoadingState(message: 'Memuat dashboard...'),
            };
          },
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.dashboard,
    required this.isWide,
    required this.maxWidth,
  });

  final DashboardEntity dashboard;
  final bool isWide;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final activeProjects = dashboard.activeProjects;
    final activities = dashboard.activities;
    final horizontal = isWide ? AppSpacing.lg : AppSpacing.md;
    final contentWidth = (maxWidth - horizontal * 2).clamp(0.0, double.infinity);
    final columnWidth = ((contentWidth - AppSpacing.lg) / 2).clamp(
      0.0,
      double.infinity,
    );

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (dashboard.isFromCache)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontal,
                AppSpacing.md,
                horizontal,
                0,
              ),
              child: OfflineBanner(cachedAt: dashboard.cachedAt),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontal,
              AppSpacing.md,
              horizontal,
              0,
            ),
            child: const DashboardHeader(),
          ),
        ),
        if (isWide)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              horizontal,
              AppSpacing.lg,
              horizontal,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: PortfolioCard(
                        data: dashboard.portfolioByStatus,
                        totalProjects: dashboard.totalProjects,
                        width: columnWidth,
                        expanded: true,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: _WideDashboardSidebar(
                        projects: activeProjects,
                        width: columnWidth,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontal,
                AppSpacing.lg,
                horizontal,
                0,
              ),
              child: PortfolioCard(
                data: dashboard.portfolioByStatus,
                totalProjects: dashboard.totalProjects,
                width: contentWidth,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontal,
                AppSpacing.lg,
                horizontal,
                0,
              ),
              child: const TodayMeetingsSection(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontal,
                AppSpacing.lg,
                horizontal,
                AppSpacing.md,
              ),
              child: SectionHeader(
                title: 'Proyek Berjalan',
                trailing: 'Lihat semua',
                onTrailingTap: () => context.pushNamed(AppRoutes.allProjects),
              ),
            ),
          ),
          if (activeProjects.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: const AppEmptyState(
                  message: 'Belum ada proyek yang sedang berjalan.',
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: horizontal),
              sliver: SliverList.separated(
                itemCount: activeProjects.length,
                itemBuilder: (context, index) {
                  final project = activeProjects[index];
                  return ProjectCard(
                    project: project,
                    compact: contentWidth < 310,
                    onTap: () => context.pushNamed(
                      AppRoutes.projectTracking,
                      pathParameters: {'projectCode': project.code},
                    ),
                  );
                },
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.md),
              ),
            ),
        ],
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontal,
              AppSpacing.lg,
              horizontal,
              AppSpacing.md,
            ),
            child: SectionHeader(
              title: 'Aktivitas Tim',
              trailing: '${activities.length} aktivitas',
            ),
          ),
        ),
        if (activities.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontal),
              child: const AppEmptyState(message: 'Belum ada aktivitas terbaru.'),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            sliver: SliverToBoxAdapter(
              child: Card(
                child: Column(
                  children: [
                    for (var index = 0; index < activities.length; index++)
                      ActivityFeedTile(
                        activity: activities[index],
                        showDivider: index != activities.length - 1,
                      ),
                  ],
                ),
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: SizedBox(height: isWide ? AppSpacing.xl : AppSpacing.xxl),
        ),
      ],
    );
  }
}

/// Kolom kanan dashboard desktop: meeting hari ini + grid proyek berjalan.
class _WideDashboardSidebar extends StatelessWidget {
  const _WideDashboardSidebar({required this.projects, required this.width});

  final List<ProjectEntity> projects;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TodayMeetingsSection(),
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(
          title: 'Proyek Berjalan',
          trailing: 'Lihat semua',
          onTrailingTap: () => context.pushNamed(AppRoutes.allProjects),
        ),
        const SizedBox(height: AppSpacing.md),
        if (projects.isEmpty)
          const AppEmptyState(
            message: 'Belum ada proyek yang sedang berjalan.',
          )
        else
          _ProjectGrid(projects: projects, width: width),
      ],
    );
  }
}

/// Grid proyek 2–3 kolom untuk dashboard desktop.
class _ProjectGrid extends StatelessWidget {
  const _ProjectGrid({required this.projects, required this.width});

  final List<ProjectEntity> projects;
  final double width;

  @override
  Widget build(BuildContext context) {
    const gap = AppSpacing.md;
    final columns = width >= 900 ? 3 : 2;
    final itemWidth = ((width - gap * (columns - 1)) / columns).clamp(
      0.0,
      double.infinity,
    );

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final project in projects)
          SizedBox(
            width: itemWidth,
            child: ProjectCard(
              project: project,
              compact: itemWidth < 310,
              onTap: () => context.pushNamed(
                AppRoutes.projectTracking,
                pathParameters: {'projectCode': project.code},
              ),
            ),
          ),
      ],
    );
  }
}
