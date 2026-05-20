import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../models/enums.dart';
import '../../providers/providers.dart';
import '../../routes/app_routes.dart';
import '../../utils/date_utils.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/loading_overlay.dart';
import '../../widgets/progress/progress_ring.dart';

/// Full project details with actions.
class ProjectDetailsScreen extends ConsumerWidget {
  const ProjectDetailsScreen({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectAsync = ref.watch(projectProvider(projectId));
    final user = ref.watch(authStateProvider).valueOrNull;

    return Scaffold(
      body: projectAsync.when(
        data: (project) {
          if (project == null) {
            return const Center(child: Text('Project not found'));
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 120,
                pinned: true,
                actions: [
                  if (user?.isStudent == true && user?.id == project.studentId) ...[
                    IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => context.push(AppRoutes.editProject(projectId))),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppColors.error),
                      onPressed: () async {
                        final ok = await showConfirmDialog(
                          context,
                          title: 'Delete project?',
                          message: 'This action cannot be undone.',
                          confirmLabel: 'Delete',
                          isDestructive: true,
                        );
                        if (ok == true) {
                          await ref.read(projectRepositoryProvider).deleteProject(projectId);
                          if (context.mounted) context.pop();
                        }
                      },
                    ),
                  ],
                ],
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(project.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Center(child: ProgressRing(percent: project.progressPercent, size: 100, strokeWidth: 8)),
                    const SizedBox(height: 24),
                    _InfoRow(label: 'Status', value: project.progressStatus.label),
                    _InfoRow(label: 'Approval', value: project.approvalStatus.label),
                    _InfoRow(label: 'Supervisor', value: project.supervisorName ?? '—'),
                    _InfoRow(label: 'Submission', value: AppDateUtils.formatDate(project.submissionDate)),
                    const SizedBox(height: 16),
                    Text(project.description, style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      children: project.technologies.map((t) => Chip(label: Text(t))).toList(),
                    ),
                    const SizedBox(height: 28),
                    _ActionTile(
                      icon: Icons.timeline,
                      title: 'Progress Tracking',
                      onTap: () => context.push(AppRoutes.projectProgress(projectId)),
                    ),
                    _ActionTile(
                      icon: Icons.comment_outlined,
                      title: 'Feedback',
                      onTap: () => context.push(AppRoutes.projectFeedback(projectId)),
                    ),
                    if (user?.isSupervisor == true) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => ref.read(projectRepositoryProvider).updateApproval(projectId, ApprovalStatus.approved),
                              child: const Text('Approve'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => ref.read(projectRepositoryProvider).updateApproval(projectId, ApprovalStatus.rejected),
                              child: const Text('Reject'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ]),
                ),
              ),
            ],
          );
        },
        loading: () => const LoadingOverlay(),
        error: (e, _) => Center(child: Text(e.toString())),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 100, child: Text(label, style: TextStyle(color: AppColors.slate))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.title, required this.onTap});
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(leading: Icon(icon, color: AppColors.indigo), title: Text(title), trailing: const Icon(Icons.chevron_right), onTap: onTap),
    );
  }
}
