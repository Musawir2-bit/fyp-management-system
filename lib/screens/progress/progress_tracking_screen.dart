import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/firebase_exception_handler.dart';
import '../../models/enums.dart';
import '../../models/progress_model.dart';
import '../../providers/providers.dart';
import '../../utils/snackbar_utils.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/progress/timeline_card.dart';

/// Weekly progress tracking with timeline.
class ProgressTrackingScreen extends ConsumerStatefulWidget {
  const ProgressTrackingScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProgressTrackingScreen> createState() => _ProgressTrackingScreenState();
}

class _ProgressTrackingScreenState extends ConsumerState<ProgressTrackingScreen> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _tasksController = TextEditingController();
  final _percentController = TextEditingController(text: '0');
  bool _showForm = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _tasksController.dispose();
    _percentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;

    setState(() => _isLoading = true);
    try {
      final progressList = await ref.read(progressRepositoryProvider).watchProjectProgress(widget.projectId).first;
      final week = progressList.isEmpty ? 1 : progressList.first.weekNumber + 1;

      var progress = ProgressModel(
        id: const Uuid().v4(),
        projectId: widget.projectId,
        studentId: user.id,
        weekNumber: week,
        title: _titleController.text.trim(),
        notes: _notesController.text.trim(),
        completedTasks: _tasksController.text.split('\n').where((e) => e.trim().isNotEmpty).toList(),
        progressPercent: int.tryParse(_percentController.text) ?? 0,
      );

      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final url = await ref.read(storageServiceProvider).uploadProgressScreenshot(
              widget.projectId,
              progress.id,
              image,
            );
        progress = ProgressModel(
          id: progress.id,
          projectId: progress.projectId,
          studentId: progress.studentId,
          weekNumber: progress.weekNumber,
          title: progress.title,
          notes: progress.notes,
          completedTasks: progress.completedTasks,
          progressPercent: progress.progressPercent,
          screenshotUrl: url,
        );
      }

      await ref.read(progressRepositoryProvider).addProgress(progress);

      final project = ref.read(projectProvider(widget.projectId)).valueOrNull;
      if (project != null) {
        await ref.read(projectRepositoryProvider).updateProject(
              project.copyWith(
                progressPercent: progress.progressPercent,
                progressStatus: progress.progressPercent >= 80
                    ? ProgressStatus.onTrack
                    : ProgressStatus.inProgress,
              ),
            );
      }

      if (mounted) {
        SnackbarUtils.showSuccess(context, 'Progress submitted');
        setState(() => _showForm = false);
        _titleController.clear();
        _notesController.clear();
        _tasksController.clear();
      }
    } catch (e) {
      if (mounted) SnackbarUtils.showError(context, FirebaseExceptionHandler.fromGeneric(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progressStream = ref.watch(progressRepositoryProvider).watchProjectProgress(widget.projectId);
    final user = ref.watch(authStateProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress Tracking')),
      floatingActionButton: user?.isStudent == true
          ? FloatingActionButton(
              onPressed: () => setState(() => _showForm = !_showForm),
              child: Icon(_showForm ? Icons.close : Icons.add),
            )
          : null,
      body: StreamBuilder<List<ProgressModel>>(
        stream: progressStream,
        builder: (context, snapshot) {
          final items = snapshot.data ?? [];

          return Column(
            children: [
              if (_showForm)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      AppTextField(controller: _titleController, label: 'Week title', hint: 'Week 9 — Testing'),
                      const SizedBox(height: 12),
                      AppTextField(controller: _notesController, label: 'Notes', maxLines: 3),
                      const SizedBox(height: 12),
                      AppTextField(controller: _tasksController, label: 'Completed tasks', hint: 'One per line', maxLines: 3),
                      const SizedBox(height: 12),
                      AppTextField(controller: _percentController, label: 'Progress %', keyboardType: TextInputType.number),
                      const SizedBox(height: 16),
                      AppButton(label: 'Submit Progress', onPressed: _submit, isLoading: _isLoading),
                    ],
                  ),
                ),
              Expanded(
                child: items.isEmpty
                    ? const EmptyStateWidget(
                        title: 'No progress yet',
                        message: 'Submit your first weekly update.',
                        icon: Icons.timeline,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: items.length,
                        itemBuilder: (_, i) => TimelineCard(
                          progress: items[i],
                          isLast: i == items.length - 1,
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
