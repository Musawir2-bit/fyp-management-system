import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/firebase_exception_handler.dart';
import '../../core/utils/validators.dart';
import '../../models/project_model.dart';
import '../../providers/providers.dart';
import '../../utils/snackbar_utils.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/loading_overlay.dart';

/// Edit existing FYP project.
class EditProjectScreen extends ConsumerStatefulWidget {
  const EditProjectScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<EditProjectScreen> createState() => _EditProjectScreenState();
}

class _EditProjectScreenState extends ConsumerState<EditProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _techController = TextEditingController();
  bool _isLoading = false;
  bool _initialized = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _techController.dispose();
    super.dispose();
  }

  void _initFields(ProjectModel project) {
    if (_initialized) return;
    _titleController.text = project.title;
    _descController.text = project.description;
    _techController.text = project.technologies.join(', ');
    _initialized = true;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final project = ref.read(projectProvider(widget.projectId)).valueOrNull;
    if (project == null) return;

    setState(() => _isLoading = true);
    try {
      final updated = project.copyWith(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        technologies: _techController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
      );
      await ref.read(projectRepositoryProvider).updateProject(updated);
      if (mounted) {
        SnackbarUtils.showSuccess(context, 'Project updated');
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
    final projectAsync = ref.watch(projectProvider(widget.projectId));

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Project')),
      body: projectAsync.when(
        data: (project) {
          if (project == null) return const Center(child: Text('Project not found'));
          _initFields(project);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  AppTextField(controller: _titleController, label: 'Title', validator: (v) => Validators.required(v, field: 'Title')),
                  const SizedBox(height: 16),
                  AppTextField(controller: _descController, label: 'Description', maxLines: 4),
                  const SizedBox(height: 16),
                  AppTextField(controller: _techController, label: 'Technologies'),
                  const SizedBox(height: 28),
                  AppButton(label: 'Save Changes', onPressed: _save, isLoading: _isLoading),
                ],
              ),
            ),
          );
        },
        loading: () => const LoadingOverlay(),
        error: (e, _) => Center(child: Text(e.toString())),
      ),
    );
  }
}
