import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/firebase_exception_handler.dart';
import '../../models/enums.dart';
import '../../models/feedback_model.dart';
import '../../providers/providers.dart';
import '../../utils/date_utils.dart';
import '../../utils/snackbar_utils.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/empty_state.dart';

/// Supervisor feedback and student view.
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _commentController = TextEditingController();
  int _rating = 4;
  bool _isLoading = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = ref.read(authStateProvider).valueOrNull;
    final project = ref.read(projectProvider(widget.projectId)).valueOrNull;
    if (user == null || project == null || _commentController.text.trim().isEmpty) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(feedbackRepositoryProvider).addFeedback(
            feedback: FeedbackModel(
              id: const Uuid().v4(),
              projectId: widget.projectId,
              supervisorId: user.id,
              supervisorName: user.fullName,
              comment: _commentController.text.trim(),
              rating: _rating,
              approvalStatus: ApprovalStatus.approved,
            ),
            studentId: project.studentId,
            projectTitle: project.title,
          );
      if (mounted) {
        SnackbarUtils.showSuccess(context, 'Feedback submitted');
        _commentController.clear();
      }
    } catch (e) {
      if (mounted) SnackbarUtils.showError(context, FirebaseExceptionHandler.fromGeneric(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final feedbackStream = ref.watch(feedbackRepositoryProvider).watchProjectFeedback(widget.projectId);

    return Scaffold(
      appBar: AppBar(title: const Text('Feedback')),
      body: Column(
        children: [
          if (user?.isSupervisor == true)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  AppTextField(controller: _commentController, label: 'Comment', maxLines: 4),
                  const SizedBox(height: 12),
                  Row(
                    children: List.generate(5, (i) {
                      return IconButton(
                        icon: Icon(i < _rating ? Icons.star : Icons.star_border, color: AppColors.softOrange),
                        onPressed: () => setState(() => _rating = i + 1),
                      );
                    }),
                  ),
                  AppButton(label: 'Submit Feedback', onPressed: _submit, isLoading: _isLoading),
                ],
              ),
            ),
          Expanded(
            child: StreamBuilder<List<FeedbackModel>>(
              stream: feedbackStream,
              builder: (context, snapshot) {
                final items = snapshot.data ?? [];
                if (items.isEmpty) {
                  return const EmptyStateWidget(
                    title: 'No feedback yet',
                    message: 'Supervisor comments will appear here.',
                    icon: Icons.comment_outlined,
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final f = items[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(f.supervisorName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                const Spacer(),
                                ...List.generate(f.rating, (_) => const Icon(Icons.star, size: 16, color: AppColors.softOrange)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(f.comment),
                            const SizedBox(height: 8),
                            Text(AppDateUtils.timeAgo(f.createdAt), style: TextStyle(color: AppColors.slate, fontSize: 12)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
