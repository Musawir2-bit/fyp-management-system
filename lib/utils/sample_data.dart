import '../models/enums.dart';
import '../models/feedback_model.dart';
import '../models/notification_model.dart';
import '../models/progress_model.dart';
import '../models/project_model.dart';

/// Sample data for UI previews and empty-state demos (not persisted).
class SampleData {
  SampleData._();

  static final projects = [
    ProjectModel(
      id: 'sample-1',
      title: 'AI-Powered Campus Navigation',
      description: 'Mobile app using ML for indoor navigation across university buildings.',
      studentId: 'student-1',
      studentName: 'Alex Johnson',
      technologies: ['Flutter', 'TensorFlow Lite', 'Firebase'],
      supervisorName: 'Dr. Sarah Mitchell',
      teamMembers: ['Alex Johnson', 'Jamie Lee'],
      submissionDate: DateTime.now().add(const Duration(days: 45)),
      progressPercent: 68,
      progressStatus: ProgressStatus.inProgress,
      approvalStatus: ApprovalStatus.approved,
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
      updatedAt: DateTime.now(),
    ),
    ProjectModel(
      id: 'sample-2',
      title: 'Blockchain Voting System',
      description: 'Secure decentralized voting platform for student elections.',
      studentId: 'student-2',
      studentName: 'Maria Garcia',
      technologies: ['Solidity', 'React', 'Node.js'],
      supervisorName: 'Dr. Sarah Mitchell',
      progressPercent: 42,
      progressStatus: ProgressStatus.atRisk,
      approvalStatus: ApprovalStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
    ),
  ];

  static final progressEntries = [
    ProgressModel(
      id: 'p1',
      projectId: 'sample-1',
      studentId: 'student-1',
      weekNumber: 8,
      title: 'Week 8 — UI Integration',
      notes: 'Completed dashboard screens and connected Firestore streams.',
      completedTasks: ['Auth flow', 'Dashboard layout', 'Project CRUD'],
      progressPercent: 68,
      approvalStatus: ApprovalStatus.approved,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    ProgressModel(
      id: 'p2',
      projectId: 'sample-1',
      studentId: 'student-1',
      weekNumber: 7,
      title: 'Week 7 — Backend Setup',
      notes: 'Configured Firebase and repository layer.',
      completedTasks: ['Firebase init', 'Models', 'Repositories'],
      progressPercent: 55,
      approvalStatus: ApprovalStatus.approved,
      createdAt: DateTime.now().subtract(const Duration(days: 9)),
    ),
  ];

  static final feedbackList = [
    FeedbackModel(
      id: 'f1',
      projectId: 'sample-1',
      supervisorId: 'sup-1',
      supervisorName: 'Dr. Sarah Mitchell',
      comment: 'Excellent progress on the UI. Consider adding offline support for navigation.',
      rating: 4,
      approvalStatus: ApprovalStatus.approved,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  static final notifications = [
    NotificationModel(
      id: 'n1',
      userId: 'user-1',
      title: 'Feedback received',
      body: 'Dr. Mitchell left feedback on your Week 8 progress.',
      type: NotificationType.feedback,
      isRead: false,
      projectId: 'sample-1',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    NotificationModel(
      id: 'n2',
      userId: 'user-1',
      title: 'Deadline approaching',
      body: 'Project submission due in 45 days.',
      type: NotificationType.deadline,
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  static List<double> weeklyChartData() => [20, 35, 42, 48, 55, 60, 65, 68];
}
