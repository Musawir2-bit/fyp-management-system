import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/firebase_exception_handler.dart';
import '../../core/utils/validators.dart';
import '../../providers/providers.dart';
import '../../utils/snackbar_utils.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/auth_scaffold.dart';

/// Password reset via Firebase Auth email.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).resetPassword(_emailController.text);
      setState(() => _sent = true);
      if (mounted) SnackbarUtils.showSuccess(context, 'Reset link sent to your email');
    } catch (e) {
      if (mounted) SnackbarUtils.showError(context, FirebaseExceptionHandler.fromGeneric(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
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
              _sent ? 'Check your inbox' : 'Forgot your password?',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  _sent
                      ? 'We sent a password reset link to ${_emailController.text}'
                      : 'Enter your email and we\'ll send you a reset link.',
                  style: TextStyle(color: AppColors.slate),
                ),
                const SizedBox(height: 32),
                if (!_sent) ...[
                  AppTextField(
                    controller: _emailController,
                    label: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 24),
                  AppButton(label: 'Send Reset Link', onPressed: _reset, isLoading: _isLoading),
                ] else
            AppButton(label: 'Back to Login', onPressed: () => context.pop()),
          ],
        ),
      ),
    );
  }
}
