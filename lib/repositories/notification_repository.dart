import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../models/notification_model.dart';

/// In-app notifications repository.
class NotificationRepository {
  NotificationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<NotificationModel>> watchUserNotifications(String userId) {
    return _firestore
        .collection(AppConstants.notificationsCollection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final notifications =
              snapshot.docs.map(NotificationModel.fromFirestore).toList();
          notifications.sort(
            (a, b) =>
                (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
          );
          return notifications.take(50).toList();
        });
  }

  Future<void> markAsRead(String notificationId) async {
    await _firestore.collection(AppConstants.notificationsCollection).doc(notificationId).update({
      'isRead': true,
    });
  }

  Future<void> markAllAsRead(String userId) async {
    final batch = _firestore.batch();
    final snap = await _firestore
        .collection(AppConstants.notificationsCollection)
        .where('userId', isEqualTo: userId)
        .get();

    for (final doc in snap.docs) {
      if (doc.data()['isRead'] == true) continue;
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }
}
