import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import 'enums.dart';

/// Project submission in Firestore `submissions` collection.
class SubmissionModel extends Equatable {
  const SubmissionModel({
    required this.id,
    required this.projectId,
    required this.studentId,
    required this.title,
    required this.description,
    this.fileUrl,
    this.approvalStatus = ApprovalStatus.pending,
    this.supervisorComment,
    this.createdAt,
  });

  final String id;
  final String projectId;
  final String studentId;
  final String title;
  final String description;
  final String? fileUrl;
  final ApprovalStatus approvalStatus;
  final String? supervisorComment;
  final DateTime? createdAt;

  factory SubmissionModel.fromFirestore(DocumentSnapshot doc) {
    return SubmissionModel.fromMap(doc.data()! as Map<String, dynamic>, doc.id);
  }

  factory SubmissionModel.fromMap(Map<String, dynamic> map, String id) {
    return SubmissionModel(
      id: id,
      projectId: map['projectId'] as String? ?? '',
      studentId: map['studentId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      fileUrl: map['fileUrl'] as String?,
      approvalStatus: ApprovalStatus.fromString(map['approvalStatus'] as String?),
      supervisorComment: map['supervisorComment'] as String?,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'projectId': projectId,
      'studentId': studentId,
      'title': title,
      'description': description,
      'fileUrl': fileUrl,
      'approvalStatus': approvalStatus.value,
      'supervisorComment': supervisorComment,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  @override
  List<Object?> get props => [id, projectId, approvalStatus];
}
