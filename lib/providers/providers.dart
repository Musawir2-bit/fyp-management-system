import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../repositories/auth_repository.dart';
import '../repositories/feedback_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/progress_repository.dart';
import '../repositories/project_repository.dart';
import '../services/storage_service.dart';
import '../models/enums.dart';
import '../models/project_model.dart';
import '../models/user_model.dart';

// Repositories
final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());
final projectRepositoryProvider = Provider<ProjectRepository>((ref) => ProjectRepository());
final progressRepositoryProvider = Provider<ProgressRepository>((ref) => ProgressRepository());
final feedbackRepositoryProvider = Provider<FeedbackRepository>((ref) => FeedbackRepository());
final notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) => NotificationRepository());
final storageServiceProvider = Provider<StorageService>((ref) => StorageService());

// Theme mode
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system) {
    _load();
  }

  static const _key = 'theme_mode';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final index = prefs.getInt(_key);
    if (index != null) state = ThemeMode.values[index];
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, mode.index);
  }
}

// Auth state
final authStateProvider = StreamProvider<UserModel?>((ref) {
  return ref.watch(authRepositoryProvider).currentUserStream;
});

// Student projects
final studentProjectsProvider = StreamProvider.family<List<ProjectModel>, String>((ref, studentId) {
  return ref.watch(projectRepositoryProvider).watchStudentProjects(studentId);
});

// Supervisor projects
final supervisorProjectsProvider =
    StreamProvider.family<List<ProjectModel>, String>((ref, supervisorId) {
  return ref.watch(projectRepositoryProvider).watchSupervisorProjects(supervisorId);
});

// Single project
final projectProvider = StreamProvider.family<ProjectModel?, String>((ref, projectId) {
  return ref.watch(projectRepositoryProvider).watchProject(projectId);
});

// Search/filter state
final projectSearchQueryProvider = StateProvider<String>((ref) => '');
final projectStatusFilterProvider = StateProvider<ProgressStatus?>((ref) => null);
final projectSortProvider = StateProvider<ProjectSortOption>((ref) => ProjectSortOption.newest);
