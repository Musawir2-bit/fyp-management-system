/// User role in the FYP system.
enum UserRole {
  student('student', 'Student'),
  supervisor('supervisor', 'Supervisor');

  const UserRole(this.value, this.label);
  final String value;
  final String label;

  static UserRole fromString(String? value) {
    return UserRole.values.firstWhere(
      (r) => r.value == value,
      orElse: () => UserRole.student,
    );
  }
}

/// Project progress lifecycle status.
enum ProgressStatus {
  notStarted('not_started', 'Not Started'),
  inProgress('in_progress', 'In Progress'),
  onTrack('on_track', 'On Track'),
  atRisk('at_risk', 'At Risk'),
  completed('completed', 'Completed');

  const ProgressStatus(this.value, this.label);
  final String value;
  final String label;

  static ProgressStatus fromString(String? value) {
    return ProgressStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => ProgressStatus.notStarted,
    );
  }
}

/// Supervisor approval status for projects/submissions.
enum ApprovalStatus {
  pending('pending', 'Pending'),
  approved('approved', 'Approved'),
  rejected('rejected', 'Rejected'),
  revision('revision', 'Needs Revision');

  const ApprovalStatus(this.value, this.label);
  final String value;
  final String label;

  static ApprovalStatus fromString(String? value) {
    return ApprovalStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => ApprovalStatus.pending,
    );
  }
}

/// Notification type for the activity feed.
enum NotificationType {
  feedback('feedback', 'Feedback'),
  approval('approval', 'Approval'),
  progress('progress', 'Progress'),
  deadline('deadline', 'Deadline'),
  system('system', 'System');

  const NotificationType(this.value, this.label);
  final String value;
  final String label;

  static NotificationType fromString(String? value) {
    return NotificationType.values.firstWhere(
      (t) => t.value == value,
      orElse: () => NotificationType.system,
    );
  }
}

/// Sort options for project lists.
enum ProjectSortOption {
  newest('newest', 'Newest First'),
  oldest('oldest', 'Oldest First'),
  titleAsc('title_asc', 'Title A-Z'),
  progressDesc('progress_desc', 'Progress High-Low');

  const ProjectSortOption(this.value, this.label);
  final String value;
  final String label;
}
