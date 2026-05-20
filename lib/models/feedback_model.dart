import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import 'enums.dart';

/// Supervisor feedback in Firestore `feedback` collection.
class FeedbackModel extends Equatable {
  const FeedbackModel({
    required this.id,
    required this.projectId,
    required this.supervisorId,
    required this.supervisorName,
    required this.comment,
    this.rating = 0,
    this.approvalStatus = ApprovalStatus.pending,
    this.progressId,
    this.createdAt,
  });

  final String id;
  final String projectId;
  final String supervisorId;
  final String supervisorName;
  final String comment;
  final int rating;
  final ApprovalStatus approvalStatus;
  final String? progressId;
  final DateTime? createdAt;

  factory FeedbackModel.fromFirestore(DocumentSnapshot doc) {
    return FeedbackModel.fromMap(doc.data()! as Map<String, dynamic>, doc.id);
  }

  factory FeedbackModel.fromMap(Map<String, dynamic> map, String id) {
    return FeedbackModel(
      id: id,
      projectId: map['projectId'] as String? ?? '',
      supervisorId: map['supervisorId'] as String? ?? '',
      supervisorName: map['supervisorName'] as String? ?? '',
      comment: map['comment'] as String? ?? '',
      rating: (map['rating'] as num?)?.toInt() ?? 0,
      approvalStatus: ApprovalStatus.fromString(map['approvalStatus'] as String?),
      progressId: map['progressId'] as String?,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'projectId': projectId,
      'supervisorId': supervisorId,
      'supervisorName': supervisorName,
      'comment': comment,
      'rating': rating,
      'approvalStatus': approvalStatus.value,
      'progressId': progressId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  @override
  List<Object?> get props => [id, projectId, rating, approvalStatus];
}
