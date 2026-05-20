import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/providers.dart';
import '../routes/app_routes.dart';
import '../widgets/common/confirm_dialog.dart';

/// Signs the user out, clears cached auth state, and navigates to login.
Future<void> performSignOut(BuildContext context, WidgetRef ref) async {
  final confirmed = await showConfirmDialog(
    context,
    title: 'Sign out?',
    message: 'You will need to sign in again to access your projects.',
    confirmLabel: 'Sign Out',
    isDestructive: true,
  );
  if (confirmed != true || !context.mounted) return;

  await ref.read(authRepositoryProvider).signOut();
  ref.invalidate(authStateProvider);

  if (context.mounted) {
    context.go(AppRoutes.login);
  }
}
