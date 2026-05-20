import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../models/feedback_model.dart';
import '../models/notification_model.dart';
import '../models/enums.dart';

/// Supervisor feedback repository.
class FeedbackRepository {
  FeedbackRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final _uuid = const Uuid();

  Stream<List<FeedbackModel>> watchProjectFeedback(String projectId) {
    return _firestore
        .collection(AppConstants.feedbackCollection)
        .where('projectId', isEqualTo: projectId)
        .snapshots()
        .map((snapshot) {
          final feedback =
              snapshot.docs.map(FeedbackModel.fromFirestore).toList();
          feedback.sort(
            (a, b) =>
                (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
          );
          return feedback;
        });
  }

  Future<FeedbackModel> addFeedback({
    required FeedbackModel feedback,
    required String studentId,
    required String projectTitle,
  }) async {
    try {
      final id = _uuid.v4();
      await _firestore.collection(AppConstants.feedbackCollection).doc(id).set(feedback.toMap());

      // Notify student
      await _firestore.collection(AppConstants.notificationsCollection).doc(_uuid.v4()).set(
            NotificationModel(
              id: '',
              userId: studentId,
              title: 'New feedback on $projectTitle',
              body: feedback.comment.length > 80
                  ? '${feedback.comment.substring(0, 80)}...'
                  : feedback.comment,
              type: NotificationType.feedback,
              projectId: feedback.projectId,
            ).toMap(),
          );

      final doc = await _firestore.collection(AppConstants.feedbackCollection).doc(id).get();
      return FeedbackModel.fromFirestore(doc);
    } catch (e) {
      throw FirestoreException('Failed to add feedback: $e');
    }
  }
}
