import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../models/enums.dart';
import '../../models/project_model.dart';
import '../../providers/providers.dart';
import '../../routes/app_routes.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_overlay.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/dashboard/dashboard_header.dart';
import '../../widgets/dashboard/stat_card.dart';
import '../../widgets/progress/progress_ring.dart';

/// Supervisor dashboard — assigned students and project reviews.
class SupervisorDashboardScreen extends ConsumerWidget {
  const SupervisorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    if (user == null) return const LoadingOverlay();

    final projectsAsync = ref.watch(supervisorProjectsProvider(user.id));

    return Scaffold(
      body: SafeArea(
        child: projectsAsync.when(
          data: (projects) => _SupervisorBody(supervisorName: user.fullName, projects: projects),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => EmptyStateWidget(
            title: 'Could not load students',
            message: e.toString(),
            onAction: () => ref.invalidate(supervisorProjectsProvider(user.id)),
            actionLabel: 'Retry',
          ),
        ),
      ),
    );
  }
}

class _SupervisorBody extends StatelessWidget {
  const _SupervisorBody({required this.supervisorName, required this.projects});

  final String supervisorName;
  final List<ProjectModel> projects;

  @override
  Widget build(BuildContext context) {
    final pendingReview = projects.where((p) => p.approvalStatus == ApprovalStatus.pending).length;
    final atRisk = projects.where((p) => p.progressStatus == ProgressStatus.atRisk).length;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: Responsive.screenPadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DashboardHeader(
                  greeting: 'Supervisor Panel',
                  subtitle: 'Welcome, ${supervisorName.split(' ').first}',
                  trailing: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.groups_outlined, color: Colors.white, size: 28),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(child: StatCard(title: 'Students', value: '${projects.length}', icon: Icons.people_outline, accentColor: AppColors.indigo)),
                    const SizedBox(width: 12),
                    Expanded(child: StatCard(title: 'Pending Review', value: '$pendingReview', icon: Icons.rate_review_outlined, accentColor: AppColors.softOrange)),
                    const SizedBox(width: 12),
                    Expanded(child: StatCard(title: 'At Risk', value: '$atRisk', icon: Icons.warning_amber_outlined, accentColor: AppColors.error)),
                  ],
                ),
                const SizedBox(height: 28),
                const SectionHeader(title: 'Assigned Projects'),
              ],
            ),
          ),
        ),
        if (projects.isEmpty)
          const SliverFillRemaining(
            child: EmptyStateWidget(
              title: 'No assigned projects',
              message: 'Students will appear here when they assign you as supervisor.',
              icon: Icons.groups_outlined,
            ),
          )
        else
          SliverPadding(
            padding: Responsive.screenPadding(context).copyWith(top: 0),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final p = projects[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: ProgressRing(percent: p.progressPercent, size: 48, strokeWidth: 4),
                      title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(p.studentName),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(AppRoutes.projectDetails(p.id)),
                    ),
                  );
                },
                childCount: projects.length,
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}
