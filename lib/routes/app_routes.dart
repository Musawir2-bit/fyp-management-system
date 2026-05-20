/// Named route paths for GoRouter.
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const forgotPassword = '/forgot-password';
  static const studentDashboard = '/student';
  static const supervisorDashboard = '/supervisor';
  static const addProject = '/projects/add';
  static const search = '/search';
  static const notifications = '/notifications';
  static const profile = '/profile';
  static const settings = '/settings';

  static String editProject(String id) => '/projects/$id/edit';
  static String projectDetails(String id) => '/projects/$id';
  static String projectProgress(String id) => '/projects/$id/progress';
  static String projectFeedback(String id) => '/projects/$id/feedback';
}
