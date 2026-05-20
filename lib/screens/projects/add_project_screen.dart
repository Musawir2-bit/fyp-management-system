import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/firebase_exception_handler.dart';
import '../../core/utils/validators.dart';
import '../../models/enums.dart';
import '../../models/project_model.dart';
import '../../providers/providers.dart';
import '../../utils/snackbar_utils.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

/// Create new FYP project.
class AddProjectScreen extends ConsumerStatefulWidget {
  const AddProjectScreen({super.key});

  @override
  ConsumerState<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends ConsumerState<AddProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _techController = TextEditingController();
  final _supervisorController = TextEditingController();
  final _teamController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _techController.dispose();
    _supervisorController.dispose();
    _teamController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;

    setState(() => _isLoading = true);
    try {
      final project = ProjectModel(
        id: const Uuid().v4(),
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        studentId: user.id,
        studentName: user.fullName,
        technologies: _techController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        supervisorName: _supervisorController.text.trim().isEmpty ? null : _supervisorController.text.trim(),
        teamMembers: _teamController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        submissionDate: DateTime.now().add(const Duration(days: 120)),
        progressStatus: ProgressStatus.notStarted,
        approvalStatus: ApprovalStatus.pending,
        createdAt: DateTime.now(),
      );

      await ref.read(projectRepositoryProvider).createProject(project);
      if (mounted) {
        SnackbarUtils.showSuccess(context, 'Project created');
        context.pop();
      }
    } catch (e) {
      if (mounted) SnackbarUtils.showError(context, FirebaseExceptionHandler.fromGeneric(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Project')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              AppTextField(controller: _titleController, label: 'Project title', validator: (v) => Validators.required(v, field: 'Title')),
              const SizedBox(height: 16),
              AppTextField(controller: _descController, label: 'Description', maxLines: 4, validator: (v) => Validators.required(v, field: 'Description')),
              const SizedBox(height: 16),
              AppTextField(controller: _techController, label: 'Technologies', hint: 'Flutter, Firebase, Python'),
              const SizedBox(height: 16),
              AppTextField(controller: _supervisorController, label: 'Supervisor name'),
              const SizedBox(height: 16),
              AppTextField(controller: _teamController, label: 'Team members', hint: 'Name1, Name2'),
              const SizedBox(height: 28),
              AppButton(label: 'Create Project', onPressed: _save, isLoading: _isLoading),
            ],
          ),
        ),
      ),
    );
  }
}
