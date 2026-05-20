/// Application-wide constants.
class AppConstants {
  AppConstants._();

  static const String appName = 'FYP Management System';
  static const String appTagline = 'Manage your final year project with ease';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String projectsCollection = 'projects';
  static const String progressCollection = 'progress';
  static const String feedbackCollection = 'feedback';
  static const String submissionsCollection = 'submissions';
  static const String notificationsCollection = 'notifications';

  // Storage paths
  static const String profileImagesPath = 'profile_images';
  static const String projectDocumentsPath = 'project_documents';
  static const String progressScreenshotsPath = 'progress_screenshots';

  static const int projectsPageSize = 15;
  static const int minPasswordLength = 8;
  static const Duration splashDuration = Duration(milliseconds: 2200);
  static const Duration animationDuration = Duration(milliseconds: 300);
}
