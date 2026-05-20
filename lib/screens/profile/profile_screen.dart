import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/firebase_exception_handler.dart';
import '../../providers/providers.dart';
import '../../routes/app_routes.dart';
import '../../utils/auth_actions.dart';
import '../../utils/snackbar_utils.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

/// User profile with photo upload and edit.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  final _deptController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _editing = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _deptController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;

    final image = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 512);
    if (image == null) return;

    setState(() => _isLoading = true);
    try {
      final url = await ref.read(storageServiceProvider).uploadProfileImage(user.id, image);
      final updated = user.copyWith(photoUrl: url);
      await ref.read(authRepositoryProvider).updateProfile(updated);
      if (mounted) SnackbarUtils.showSuccess(context, 'Photo updated');
    } catch (e) {
      if (mounted) SnackbarUtils.showError(context, FirebaseExceptionHandler.fromGeneric(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _save() async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;

    setState(() => _isLoading = true);
    try {
      final updated = user.copyWith(
        fullName: _nameController.text.trim(),
        department: _deptController.text.trim(),
        phone: _phoneController.text.trim(),
      );
      await ref.read(authRepositoryProvider).updateProfile(updated);
      if (mounted) {
        SnackbarUtils.showSuccess(context, 'Profile updated');
        setState(() => _editing = false);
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

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_editing) {
      _nameController.text = user.fullName;
      _deptController.text = user.department ?? '';
      _phoneController.text = user.phone ?? '';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: Icon(_editing ? Icons.close : Icons.edit_outlined),
            onPressed: () => setState(() => _editing = !_editing),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickPhoto,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 52,
                          backgroundColor: AppColors.indigo.withValues(alpha: 0.12),
                          backgroundImage:
                              user.photoUrl != null ? CachedNetworkImageProvider(user.photoUrl!) : null,
                          child: user.photoUrl == null
                              ? Text(
                                  user.fullName[0].toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.indigo,
                                  ),
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: AppColors.indigo,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.fullName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(user.email, style: TextStyle(color: AppColors.slate)),
                  const SizedBox(height: 12),
                  Chip(
                    avatar: Icon(
                      user.isSupervisor ? Icons.supervisor_account : Icons.school_outlined,
                      size: 18,
                      color: AppColors.indigo,
                    ),
                    label: Text(user.role.label),
                    side: BorderSide(color: AppColors.indigo.withValues(alpha: 0.2)),
                    backgroundColor: AppColors.indigo.withValues(alpha: 0.08),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Account details',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  if (_editing) ...[
                    AppTextField(controller: _nameController, label: 'Full name'),
                    const SizedBox(height: 16),
                    AppTextField(controller: _deptController, label: 'Department'),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _phoneController,
                      label: 'Phone',
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 20),
                    AppButton(label: 'Save changes', onPressed: _save, isLoading: _isLoading),
                  ] else ...[
                    _ProfileRow(icon: Icons.business, label: 'Department', value: user.department ?? '—'),
                    _ProfileRow(icon: Icons.phone, label: 'Phone', value: user.phone ?? '—'),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'Sign Out',
            variant: AppButtonVariant.danger,
            icon: Icons.logout,
            onPressed: () => performSignOut(context, ref),
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.indigo.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.indigo, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: AppColors.slate)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
