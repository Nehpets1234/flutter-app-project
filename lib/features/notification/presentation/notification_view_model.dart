import 'package:flutter/material.dart';
import 'package:salon_booking_app/models/notification.dart' as notif_model;
import 'package:salon_booking_app/utils/notification_service.dart';

class NotificationViewModel with ChangeNotifier {
  final NotificationService _notificationService;
  final String _currentUserId;
  
  List<notif_model.Notification> _notifications = [];
  bool _isLoading = false;
  String? _error;
  
  // For admin notifications
  List<notif_model.Notification> _adminNotifications = [];

  NotificationViewModel(
    this._notificationService,
    this._currentUserId,
  );

  // Getters
  List<notif_model.Notification> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<notif_model.Notification> get adminNotifications => _adminNotifications;

  int get unreadCount => _notifications.where((n) => !n.read).length;
  int get adminUnreadCount => _adminNotifications.where((n) => !n.read).length;

  /// Listen to user notifications
  void startListeningToNotifications() {
    _notificationService.getUserNotificationsStream(_currentUserId).listen((notifications) {
      _notifications = notifications;
      print('📬 NotificationViewModel: Loaded ${notifications.length} notifications');
      notifyListeners();
    }, onError: (e) {
      _error = e.toString();
      print('❌ NotificationViewModel.startListeningToNotifications: Error - $e');
      notifyListeners();
    });
  }

  /// Listen to admin notifications
  void startListeningToAdminNotifications() {
    _notificationService.getAdminNotificationsStream().listen((notifications) {
      _adminNotifications = notifications;
      print('📬 NotificationViewModel: Loaded ${notifications.length} admin notifications');
      notifyListeners();
    }, onError: (e) {
      _error = e.toString();
      print('❌ NotificationViewModel.startListeningToAdminNotifications: Error - $e');
      notifyListeners();
    });
  }

  /// Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _notificationService.markAsRead(_currentUserId, notificationId);
      print('✅ NotificationViewModel.markAsRead: Notification marked as read');
    } catch (e) {
      _error = e.toString();
      print('❌ NotificationViewModel.markAsRead: Error - $e');
      notifyListeners();
    }
  }

  /// Mark admin notification as read
  Future<void> markAdminNotificationAsRead(String notificationId) async {
    try {
      await _notificationService.markAdminNotificationAsRead(notificationId);
      print('✅ NotificationViewModel.markAdminNotificationAsRead: Admin notification marked as read');
    } catch (e) {
      _error = e.toString();
      print('❌ NotificationViewModel.markAdminNotificationAsRead: Error - $e');
      notifyListeners();
    }
  }

  /// Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _notificationService.deleteNotification(_currentUserId, notificationId);
      _notifications.removeWhere((n) => n.id == notificationId);
      print('✅ NotificationViewModel.deleteNotification: Notification deleted');
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      print('❌ NotificationViewModel.deleteNotification: Error - $e');
      notifyListeners();
    }
  }

  /// Delete admin notification
  Future<void> deleteAdminNotification(String notificationId) async {
    try {
      await _notificationService.deleteAdminNotification(notificationId);
      _adminNotifications.removeWhere((n) => n.id == notificationId);
      print('✅ NotificationViewModel.deleteAdminNotification: Admin notification deleted');
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      print('❌ NotificationViewModel.deleteAdminNotification: Error - $e');
      notifyListeners();
    }
  }

  /// Mark all as read
  Future<void> markAllAsRead() async {
    try {
      await _notificationService.markAllAsRead(_currentUserId);
      print('✅ NotificationViewModel.markAllAsRead: All notifications marked as read');
    } catch (e) {
      _error = e.toString();
      print('❌ NotificationViewModel.markAllAsRead: Error - $e');
      notifyListeners();
    }
  }

  /// Clear all notifications
  Future<void> clearAllNotifications() async {
    try {
      await _notificationService.deleteAllNotifications(_currentUserId);
      _notifications.clear();
      print('✅ NotificationViewModel.clearAllNotifications: All notifications cleared');
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      print('❌ NotificationViewModel.clearAllNotifications: Error - $e');
      notifyListeners();
    }
  }
}
