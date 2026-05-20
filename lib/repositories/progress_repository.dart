import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../models/enums.dart';
import '../models/progress_model.dart';

/// Weekly progress tracking repository.
class ProgressRepository {
  ProgressRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final _uuid = const Uuid();

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(AppConstants.progressCollection);

  Stream<List<ProgressModel>> watchProjectProgress(String projectId) {
    return _collection
        .where('projectId', isEqualTo: projectId)
        .snapshots()
        .map((snapshot) {
          final progress =
              snapshot.docs.map(ProgressModel.fromFirestore).toList();
          progress.sort((a, b) => b.weekNumber.compareTo(a.weekNumber));
          return progress;
        });
  }

  Future<ProgressModel> addProgress(ProgressModel progress) async {
    try {
      final id = progress.id.isEmpty ? _uuid.v4() : progress.id;
      await _collection.doc(id).set(progress.toMap());
      final doc = await _collection.doc(id).get();
      return ProgressModel.fromFirestore(doc);
    } catch (e) {
      throw FirestoreException('Failed to add progress: $e');
    }
  }

  Future<void> updateApproval(String progressId, ApprovalStatus status) async {
    await _collection.doc(progressId).update({
      'approvalStatus': status.value,
    });
  }
}
