import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification.dart' as notif_model;

class NotificationService {
  final FirebaseFirestore _firestore;

  NotificationService(this._firestore);

  /// Save notification for a user
  Future<void> saveNotification(notif_model.Notification notification) async {
    try {
      await _firestore
          .collection('users')
          .doc(notification.userId)
          .collection('notifications')
          .doc(notification.id)
          .set(notification.toJson());
    } catch (e) {
      print('❌ NotificationService.saveNotification: Error - $e');
    }
  }

  /// Save notification for admin
  Future<void> saveAdminNotification(notif_model.Notification notification) async {
    try {
      await _firestore
          .collection('admin_notifications')
          .doc(notification.id)
          .set(notification.toJson());
    } catch (e) {
      print('❌ NotificationService.saveAdminNotification: Error - $e');
    }
  }

  /// Get user notifications as stream
  Stream<List<notif_model.Notification>> getUserNotificationsStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) {
            try {
              return notif_model.Notification.fromJson({
                'id': doc.id,
                ...doc.data(),
              });
            } catch (e) {
              print('❌ NotificationService.getUserNotificationsStream: Parse error - $e');
              return null;
            }
          })
          .whereType<notif_model.Notification>()
          .toList();
    });
  }

  /// Get admin notifications as stream
  Stream<List<notif_model.Notification>> getAdminNotificationsStream() {
    return _firestore
        .collection('admin_notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) {
            try {
              return notif_model.Notification.fromJson({
                'id': doc.id,
                ...doc.data(),
              });
            } catch (e) {
              print('❌ NotificationService.getAdminNotificationsStream: Parse error - $e');
              return null;
            }
          })
          .whereType<notif_model.Notification>()
          .toList();
    });
  }

  /// Mark notification as read
  Future<void> markAsRead(String userId, String notificationId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .doc(notificationId)
          .update({'read': true});
    } catch (e) {
      print('❌ NotificationService.markAsRead: Error - $e');
    }
  }

  /// Mark admin notification as read
  Future<void> markAdminNotificationAsRead(String notificationId) async {
    try {
      await _firestore
          .collection('admin_notifications')
          .doc(notificationId)
          .update({'read': true});
    } catch (e) {
      print('❌ NotificationService.markAdminNotificationAsRead: Error - $e');
    }
  }

  /// Delete notification
  Future<void> deleteNotification(String userId, String notificationId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .doc(notificationId)
          .delete();
    } catch (e) {
      print('❌ NotificationService.deleteNotification: Error - $e');
    }
  }

  /// Delete admin notification
  Future<void> deleteAdminNotification(String notificationId) async {
    try {
      await _firestore
          .collection('admin_notifications')
          .doc(notificationId)
          .delete();
    } catch (e) {
      print('❌ NotificationService.deleteAdminNotification: Error - $e');
    }
  }

  /// Mark all user notifications as read
  Future<void> markAllAsRead(String userId) async {
    try {
      final batch = _firestore.batch();
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .where('read', isEqualTo: false)
          .get();

      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {'read': true});
      }

      await batch.commit();
    } catch (e) {
      print('❌ NotificationService.markAllAsRead: Error - $e');
    }
  }

  /// Delete all user notifications
  Future<void> deleteAllNotifications(String userId) async {
    try {
      final batch = _firestore.batch();
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .get();

      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      print('❌ NotificationService.deleteAllNotifications: Error - $e');
    }
  }
}
