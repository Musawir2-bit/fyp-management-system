import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/providers.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/feedback/feedback_screen.dart';
import '../screens/home/student_shell.dart';
import '../screens/home/supervisor_shell.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/settings_screen.dart';
import '../screens/projects/add_project_screen.dart';
import '../screens/projects/edit_project_screen.dart';
import '../screens/projects/project_details_screen.dart';
import '../screens/progress/progress_tracking_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/splash/splash_screen.dart';
import 'app_routes.dart';
import 'go_router_refresh.dart';

final _routerRefreshProvider = Provider<GoRouterRefreshNotifier>((ref) {
  final notifier = GoRouterRefreshNotifier(
    ref.watch(authRepositoryProvider).authStateChanges,
  );
  ref.onDispose(notifier.dispose);
  return notifier;
});

final routerProvider = Provider<GoRouter>((ref) {
  final refreshListenable = ref.watch(_routerRefreshProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final path = state.matchedLocation;
      final isAuthRoute = path == AppRoutes.login ||
          path == AppRoutes.signup ||
          path == AppRoutes.forgotPassword;
      final isSplash = path == AppRoutes.splash;

      final authState = ref.read(authStateProvider);

      return authState.when(
        data: (user) {
          if (isSplash) return null;
          if (user == null && !isAuthRoute) return AppRoutes.login;
          if (user != null && isAuthRoute) {
            return user.isSupervisor
                ? AppRoutes.supervisorDashboard
                : AppRoutes.studentDashboard;
          }
          return null;
        },
        loading: () => isSplash || isAuthRoute ? null : null,
        error: (_, __) => isAuthRoute ? null : AppRoutes.login,
      );
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (_, __) => _fade(const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (_, __) => _slide(const LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.signup,
        pageBuilder: (_, __) => _slide(const SignupScreen()),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        pageBuilder: (_, __) => _slide(const ForgotPasswordScreen()),
      ),
      GoRoute(
        path: AppRoutes.studentDashboard,
        pageBuilder: (_, __) => _fade(const StudentShell()),
      ),
      GoRoute(
        path: AppRoutes.supervisorDashboard,
        pageBuilder: (_, __) => _fade(const SupervisorShell()),
      ),
      GoRoute(
        path: AppRoutes.addProject,
        pageBuilder: (_, __) => _slide(const AddProjectScreen()),
      ),
      GoRoute(
        path: '/projects/:id',
        pageBuilder: (_, state) => _slide(
          ProjectDetailsScreen(projectId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/projects/:id/edit',
        pageBuilder: (_, state) => _slide(
          EditProjectScreen(projectId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/projects/:id/progress',
        pageBuilder: (_, state) => _slide(
          ProgressTrackingScreen(projectId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/projects/:id/feedback',
        pageBuilder: (_, state) => _slide(
          FeedbackScreen(projectId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.search,
        pageBuilder: (_, __) => _slide(const SearchScreen()),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        pageBuilder: (_, __) => _slide(const NotificationsScreen()),
      ),
      GoRoute(
        path: AppRoutes.profile,
        pageBuilder: (_, __) => _slide(const ProfileScreen()),
      ),
      GoRoute(
        path: AppRoutes.settings,
        pageBuilder: (_, __) => _slide(const SettingsScreen()),
      ),
    ],
  );
});

CustomTransitionPage<void> _fade(Widget child) {
  return CustomTransitionPage(
    child: child,
    transitionsBuilder: (_, animation, __, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

CustomTransitionPage<void> _slide(Widget child) {
  return CustomTransitionPage(
    child: child,
    transitionsBuilder: (_, animation, __, child) {
      final offset = Tween<Offset>(begin: const Offset(0.05, 0), end: Offset.zero);
      return SlideTransition(
        position: offset.animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
        child: FadeTransition(opacity: animation, child: child),
      );
    },
  );
}
