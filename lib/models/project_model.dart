import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import 'enums.dart';

/// FYP project document in Firestore `projects` collection.
class ProjectModel extends Equatable {
  const ProjectModel({
    required this.id,
    required this.title,
    required this.description,
    required this.studentId,
    required this.studentName,
    this.technologies = const [],
    this.supervisorId,
    this.supervisorName,
    this.teamMembers = const [],
    this.submissionDate,
    this.progressPercent = 0,
    this.progressStatus = ProgressStatus.notStarted,
    this.approvalStatus = ApprovalStatus.pending,
    this.documentUrl,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final String studentId;
  final String studentName;
  final List<String> technologies;
  final String? supervisorId;
  final String? supervisorName;
  final List<String> teamMembers;
  final DateTime? submissionDate;
  final int progressPercent;
  final ProgressStatus progressStatus;
  final ApprovalStatus approvalStatus;
  final String? documentUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ProjectModel copyWith({
    String? title,
    String? description,
    List<String>? technologies,
    String? supervisorId,
    String? supervisorName,
    List<String>? teamMembers,
    DateTime? submissionDate,
    int? progressPercent,
    ProgressStatus? progressStatus,
    ApprovalStatus? approvalStatus,
    String? documentUrl,
  }) {
    return ProjectModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      studentId: studentId,
      studentName: studentName,
      technologies: technologies ?? this.technologies,
      supervisorId: supervisorId ?? this.supervisorId,
      supervisorName: supervisorName ?? this.supervisorName,
      teamMembers: teamMembers ?? this.teamMembers,
      submissionDate: submissionDate ?? this.submissionDate,
      progressPercent: progressPercent ?? this.progressPercent,
      progressStatus: progressStatus ?? this.progressStatus,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      documentUrl: documentUrl ?? this.documentUrl,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory ProjectModel.fromFirestore(DocumentSnapshot doc) {
    return ProjectModel.fromMap(doc.data()! as Map<String, dynamic>, doc.id);
  }

  factory ProjectModel.fromMap(Map<String, dynamic> map, String id) {
    return ProjectModel(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      studentId: map['studentId'] as String? ?? '',
      studentName: map['studentName'] as String? ?? '',
      technologies: List<String>.from(map['technologies'] ?? []),
      supervisorId: map['supervisorId'] as String?,
      supervisorName: map['supervisorName'] as String?,
      teamMembers: List<String>.from(map['teamMembers'] ?? []),
      submissionDate: (map['submissionDate'] as Timestamp?)?.toDate(),
      progressPercent: (map['progressPercent'] as num?)?.toInt() ?? 0,
      progressStatus: ProgressStatus.fromString(map['progressStatus'] as String?),
      approvalStatus: ApprovalStatus.fromString(map['approvalStatus'] as String?),
      documentUrl: map['documentUrl'] as String?,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'studentId': studentId,
      'studentName': studentName,
      'technologies': technologies,
      'supervisorId': supervisorId,
      'supervisorName': supervisorName,
      'teamMembers': teamMembers,
      'submissionDate': submissionDate != null ? Timestamp.fromDate(submissionDate!) : null,
      'progressPercent': progressPercent,
      'progressStatus': progressStatus.value,
      'approvalStatus': approvalStatus.value,
      'documentUrl': documentUrl,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  @override
  List<Object?> get props => [id, title, studentId, progressPercent, approvalStatus];
}
