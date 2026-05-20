import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/firebase_exception_handler.dart';
import '../../core/utils/validators.dart';
import '../../models/enums.dart';
import '../../providers/providers.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../utils/snackbar_utils.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/auth_scaffold.dart';

/// Registration with role selection (Student / Supervisor).
class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _departmentController = TextEditingController();
  UserRole _role = UserRole.student;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final user = await ref.read(authRepositoryProvider).signUp(
            SignUpData(
              email: _emailController.text,
              password: _passwordController.text,
              fullName: _nameController.text,
              role: _role,
              department: _departmentController.text.isEmpty ? null : _departmentController.text,
            ),
          );
      if (!mounted) return;
      context.go(user.isSupervisor ? AppRoutes.supervisorDashboard : AppRoutes.studentDashboard);
    } catch (e) {
      if (mounted) SnackbarUtils.showError(context, FirebaseExceptionHandler.fromGeneric(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      maxWidth: 480,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.indigo.withValues(alpha: 0.08),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create account',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text('Join as a student or supervisor', style: TextStyle(color: AppColors.slate)),
                const SizedBox(height: 28),
                SegmentedButton<UserRole>(
                  segments: const [
                    ButtonSegment(value: UserRole.student, label: Text('Student'), icon: Icon(Icons.person)),
                    ButtonSegment(value: UserRole.supervisor, label: Text('Supervisor'), icon: Icon(Icons.supervisor_account)),
                  ],
                  selected: {_role},
                  onSelectionChanged: (s) => setState(() => _role = s.first),
                ),
                const SizedBox(height: 24),
                AppTextField(controller: _nameController, label: 'Full name', validator: Validators.name),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _emailController,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _departmentController,
                  label: 'Department (optional)',
                  hint: 'Computer Science',
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _passwordController,
                  label: 'Password',
                  obscureText: true,
                  validator: Validators.password,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _confirmController,
                  label: 'Confirm password',
                  obscureText: true,
                  validator: (v) => Validators.confirmPassword(v, _passwordController.text),
                ),
                const SizedBox(height: 28),
            AppButton(label: 'Create Account', onPressed: _signup, isLoading: _isLoading),
          ],
        ),
      ),
    );
  }
}
