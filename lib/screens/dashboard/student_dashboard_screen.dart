import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../models/enums.dart';
import '../../providers/providers.dart';
import '../../routes/app_routes.dart';
import '../../utils/date_utils.dart';
import '../../utils/sample_data.dart';
import '../../widgets/charts/weekly_progress_chart.dart';
import '../../widgets/common/empty_state.dart';
import '../../models/project_model.dart';
import '../../widgets/common/loading_overlay.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/dashboard/dashboard_header.dart';
import '../../widgets/dashboard/stat_card.dart';
import '../../widgets/projects/project_card.dart';

/// Student home dashboard with analytics and project list.
class StudentDashboardScreen extends ConsumerWidget {
  const StudentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    if (user == null) return const LoadingOverlay();

    final projectsAsync = ref.watch(studentProjectsProvider(user.id));

    return Scaffold(
      body: SafeArea(
        child: projectsAsync.when(
          data: (projects) => _DashboardBody(userName: user.fullName, projects: projects),
          loading: () => const Padding(padding: EdgeInsets.all(20), child: SkeletonList()),
          error: (e, _) => EmptyStateWidget(
            title: 'Could not load projects',
            message: e.toString(),
            actionLabel: 'Retry',
            onAction: () => ref.invalidate(studentProjectsProvider(user.id)),
          ),
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.userName, required this.projects});

  final String userName;
  final List<ProjectModel> projects;

  @override
  Widget build(BuildContext context) {
    final list = projects;
    final avgProgress = list.isEmpty
        ? 0
        : (list.map((p) => p.progressPercent).reduce((a, b) => a + b) / list.length).round();
    final pending = list.where((p) => p.approvalStatus == ApprovalStatus.pending).length;
    final nextDeadline = list.isEmpty
        ? null
        : list.map((p) => p.submissionDate).whereType<DateTime>().fold<DateTime?>(
              null,
              (a, b) => a == null || b.isBefore(a) ? b : a,
            );

    return RefreshIndicator(
      onRefresh: () async {},
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: Responsive.screenPadding(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DashboardHeader(
                    greeting: 'Hello, ${userName.split(' ').first}',
                    subtitle: 'Here\'s your FYP overview',
                    trailing: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.insights_outlined, color: Colors.white, size: 28),
                    ),
                  ),
                  const SizedBox(height: 24),
                  LayoutBuilder(
                    builder: (context, _) {
                      final cols = Responsive.gridColumns(context);
                      return GridView.count(
                        crossAxisCount: cols,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.4,
                        children: [
                          StatCard(title: 'Projects', value: '${list.length}', icon: Icons.folder_outlined, accentColor: AppColors.indigo),
                          StatCard(title: 'Avg Progress', value: '$avgProgress%', icon: Icons.trending_up, accentColor: AppColors.emerald),
                          StatCard(title: 'Pending Approval', value: '$pending', icon: Icons.pending_actions, accentColor: AppColors.softOrange),
                          if (nextDeadline != null)
                            StatCard(
                              title: 'Next Deadline',
                              value: '${AppDateUtils.daysUntil(nextDeadline)}d',
                              subtitle: AppDateUtils.formatDate(nextDeadline),
                              icon: Icons.event,
                              accentColor: AppColors.cyan,
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  const SectionHeader(title: 'Weekly Progress'),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: WeeklyProgressChart(data: SampleData.weeklyChartData()),
                    ),
                  ),
                  const SizedBox(height: 28),
                  SectionHeader(
                    title: 'My Projects',
                    actionLabel: 'View all',
                    onAction: () => context.push(AppRoutes.search),
                  ),
                ],
              ),
            ),
          ),
          if (list.isEmpty)
            const SliverFillRemaining(
              child: EmptyStateWidget(
                title: 'No projects yet',
                message: 'Tap "New Project" to create your first FYP.',
                icon: Icons.add_circle_outline,
              ),
            )
          else
            SliverPadding(
              padding: Responsive.screenPadding(context).copyWith(top: 0),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ProjectCard(project: list[i]),
                  ),
                  childCount: list.length.clamp(0, 5),
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 88)),
        ],
      ),
    );
  }
}
