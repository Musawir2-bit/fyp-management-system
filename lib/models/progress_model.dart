import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import 'enums.dart';

/// Weekly progress entry in Firestore `progress` collection.
class ProgressModel extends Equatable {
  const ProgressModel({
    required this.id,
    required this.projectId,
    required this.studentId,
    required this.weekNumber,
    required this.title,
    required this.notes,
    this.completedTasks = const [],
    this.progressPercent = 0,
    this.screenshotUrl,
    this.approvalStatus = ApprovalStatus.pending,
    this.createdAt,
  });

  final String id;
  final String projectId;
  final String studentId;
  final int weekNumber;
  final String title;
  final String notes;
  final List<String> completedTasks;
  final int progressPercent;
  final String? screenshotUrl;
  final ApprovalStatus approvalStatus;
  final DateTime? createdAt;

  factory ProgressModel.fromFirestore(DocumentSnapshot doc) {
    return ProgressModel.fromMap(doc.data()! as Map<String, dynamic>, doc.id);
  }

  factory ProgressModel.fromMap(Map<String, dynamic> map, String id) {
    return ProgressModel(
      id: id,
      projectId: map['projectId'] as String? ?? '',
      studentId: map['studentId'] as String? ?? '',
      weekNumber: (map['weekNumber'] as num?)?.toInt() ?? 1,
      title: map['title'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
      completedTasks: List<String>.from(map['completedTasks'] ?? []),
      progressPercent: (map['progressPercent'] as num?)?.toInt() ?? 0,
      screenshotUrl: map['screenshotUrl'] as String?,
      approvalStatus: ApprovalStatus.fromString(map['approvalStatus'] as String?),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'projectId': projectId,
      'studentId': studentId,
      'weekNumber': weekNumber,
      'title': title,
      'notes': notes,
      'completedTasks': completedTasks,
      'progressPercent': progressPercent,
      'screenshotUrl': screenshotUrl,
      'approvalStatus': approvalStatus.value,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  @override
  List<Object?> get props => [id, projectId, weekNumber, progressPercent];
}
