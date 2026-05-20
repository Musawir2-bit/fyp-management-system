import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/firebase_exception_handler.dart';
import '../../core/utils/validators.dart';
import '../../providers/providers.dart';
import '../../utils/auth_actions.dart';
import '../../utils/snackbar_utils.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

/// App settings — theme, password, and sign out.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    if (Validators.password(_passwordController.text) != null) {
      SnackbarUtils.showError(context, Validators.password(_passwordController.text)!);
      return;
    }
    if (_passwordController.text != _confirmController.text) {
      SnackbarUtils.showError(context, 'Passwords do not match');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).updatePassword(_passwordController.text);
      if (mounted) {
        SnackbarUtils.showSuccess(context, 'Password updated');
        _passwordController.clear();
        _confirmController.clear();
      }
    } catch (e) {
      if (mounted) SnackbarUtils.showError(context, FirebaseExceptionHandler.fromGeneric(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SettingsSection(
            title: 'Appearance',
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto)),
                ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode)),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode)),
              ],
              selected: {themeMode},
              onSelectionChanged: (s) => ref.read(themeModeProvider.notifier).setThemeMode(s.first),
            ),
          ),
          const SizedBox(height: 20),
          _SettingsSection(
            title: 'Security',
            child: Column(
              children: [
                AppTextField(controller: _passwordController, label: 'New password', obscureText: true),
                const SizedBox(height: 16),
                AppTextField(controller: _confirmController, label: 'Confirm password', obscureText: true),
                const SizedBox(height: 20),
                AppButton(
                  label: 'Update Password',
                  onPressed: _changePassword,
                  isLoading: _isLoading,
                  expand: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SettingsSection(
            title: 'About',
            child: Text(
              '${AppConstants.appName} v1.0.0',
              style: TextStyle(color: AppColors.slate),
            ),
          ),
          const SizedBox(height: 28),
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

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}
