import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../models/enums.dart';
import '../models/project_model.dart';

/// CRUD operations for FYP projects.
class ProjectRepository {
  ProjectRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final _uuid = const Uuid();

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(AppConstants.projectsCollection);

  Stream<List<ProjectModel>> watchStudentProjects(String studentId) {
    return _collection
        .where('studentId', isEqualTo: studentId)
        .snapshots()
        .map(_sortProjectsByUpdatedAt);
  }

  Stream<List<ProjectModel>> watchSupervisorProjects(String supervisorId) {
    return _collection
        .where('supervisorId', isEqualTo: supervisorId)
        .snapshots()
        .map(_sortProjectsByUpdatedAt);
  }

  List<ProjectModel> _sortProjectsByUpdatedAt(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final projects = snapshot.docs.map(ProjectModel.fromFirestore).toList();
    projects.sort(
      (a, b) => (b.updatedAt ?? DateTime(0)).compareTo(a.updatedAt ?? DateTime(0)),
    );
    return projects;
  }

  Stream<ProjectModel?> watchProject(String id) {
    return _collection.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return ProjectModel.fromFirestore(doc);
    });
  }

  Future<ProjectModel?> getProject(String id) async {
    final doc = await _collection.doc(id).get();
    if (!doc.exists) return null;
    return ProjectModel.fromFirestore(doc);
  }

  Future<ProjectModel> createProject(ProjectModel project) async {
    try {
      final id = project.id.isEmpty ? _uuid.v4() : project.id;
      final data = project.copyWith().toMap();
      await _collection.doc(id).set(data);
      final created = await getProject(id);
      return created!;
    } catch (e) {
      throw FirestoreException('Failed to create project: $e');
    }
  }

  Future<void> updateProject(ProjectModel project) async {
    try {
      await _collection.doc(project.id).update(project.toMap());
    } catch (e) {
      throw FirestoreException('Failed to update project: $e');
    }
  }

  Future<void> deleteProject(String id) async {
    try {
      await _collection.doc(id).delete();
    } catch (e) {
      throw FirestoreException('Failed to delete project: $e');
    }
  }

  Future<void> updateApproval(String projectId, ApprovalStatus status) async {
    await _collection.doc(projectId).update({
      'approvalStatus': status.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  List<ProjectModel> filterAndSort(
    List<ProjectModel> projects, {
    String query = '',
    ProgressStatus? statusFilter,
    ProjectSortOption sort = ProjectSortOption.newest,
  }) {
    var result = List<ProjectModel>.from(projects);

    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      result = result
          .where((p) =>
              p.title.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q) ||
              p.technologies.any((t) => t.toLowerCase().contains(q)))
          .toList();
    }

    if (statusFilter != null) {
      result = result.where((p) => p.progressStatus == statusFilter).toList();
    }

    switch (sort) {
      case ProjectSortOption.newest:
        result.sort((a, b) => (b.updatedAt ?? DateTime(0)).compareTo(a.updatedAt ?? DateTime(0)));
      case ProjectSortOption.oldest:
        result.sort((a, b) => (a.updatedAt ?? DateTime(0)).compareTo(b.updatedAt ?? DateTime(0)));
      case ProjectSortOption.titleAsc:
        result.sort((a, b) => a.title.compareTo(b.title));
      case ProjectSortOption.progressDesc:
        result.sort((a, b) => b.progressPercent.compareTo(a.progressPercent));
    }

    return result;
  }
}
