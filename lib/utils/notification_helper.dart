import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification.dart' as notif_model;
import '../utils/notification_service.dart';

class NotificationHelper {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final NotificationService _notificationService = NotificationService(_firestore);

  /// Send notification when appointment is booked
  static Future<void> sendAppointmentBookedNotification({
    required String customerId,
    required String appointmentId,
    String? serviceName,
    required DateTime appointmentDate,
    String? staffName,
  }) async {
    try {
      final sName = serviceName ?? 'service';
      final stName = staffName ?? 'staff';
      final notification = notif_model.Notification(
        id: '${customerId}_${DateTime.now().millisecondsSinceEpoch}',
        userId: customerId,
        title: 'Appointment Booked',
        message: 'Your $sName appointment with $stName on ${appointmentDate.toString().split(' ')[0]} has been booked.',
        type: 'appointment_booked',
        read: false,
        createdAt: DateTime.now(),
        appointmentId: appointmentId,
        metadata: {
          'serviceName': serviceName,
          'staffName': staffName,
          'appointmentDate': appointmentDate.toIso8601String(),
        },
      );

      await _notificationService.saveNotification(notification);
      print('✅ NotificationHelper.sendAppointmentBookedNotification: Sent to $customerId');
    } catch (e) {
      print('❌ NotificationHelper.sendAppointmentBookedNotification: Error - $e');
    }
  }

  /// Send notification when appointment is confirmed by admin
  static Future<void> sendAppointmentConfirmedNotification({
    required String customerId,
    required String appointmentId,
    String? serviceName,
    required DateTime appointmentDate,
  }) async {
    try {
      final sName = serviceName ?? 'service';
      final notification = notif_model.Notification(
        id: '${customerId}_${DateTime.now().millisecondsSinceEpoch}',
        userId: customerId,
        title: 'Appointment Confirmed',
        message: 'Your $sName appointment on ${appointmentDate.toString().split(' ')[0]} has been confirmed by the salon.',
        type: 'appointment_confirmed',
        read: false,
        createdAt: DateTime.now(),
        appointmentId: appointmentId,
      );

      await _notificationService.saveNotification(notification);
      print('✅ NotificationHelper.sendAppointmentConfirmedNotification: Sent to $customerId');
    } catch (e) {
      print('❌ NotificationHelper.sendAppointmentConfirmedNotification: Error - $e');
    }
  }

  /// Send notification when appointment is cancelled
  static Future<void> sendAppointmentCancelledNotification({
    required String customerId,
    required String appointmentId,
    String? serviceName,
    required String? reason,
  }) async {
    try {
      final sName = serviceName ?? 'service';
      final notification = notif_model.Notification(
        id: '${customerId}_${DateTime.now().millisecondsSinceEpoch}',
        userId: customerId,
        title: 'Appointment Cancelled',
        message: reason != null
            ? 'Your $sName appointment has been cancelled. Reason: $reason'
            : 'Your $sName appointment has been cancelled.',
        type: 'appointment_cancelled',
        read: false,
        createdAt: DateTime.now(),
        appointmentId: appointmentId,
      );

      await _notificationService.saveNotification(notification);
      print('✅ NotificationHelper.sendAppointmentCancelledNotification: Sent to $customerId');
    } catch (e) {
      print('❌ NotificationHelper.sendAppointmentCancelledNotification: Error - $e');
    }
  }

  /// Send notification for appointment reminder (24 hours before)
  static Future<void> sendAppointmentReminderNotification({
    required String customerId,
    required String appointmentId,
    String? serviceName,
    required DateTime appointmentDate,
  }) async {
    try {
      final sName = serviceName ?? 'service';
      final notification = notif_model.Notification(
        id: '${customerId}_${DateTime.now().millisecondsSinceEpoch}',
        userId: customerId,
        title: 'Appointment Reminder',
        message: 'Your $sName appointment is tomorrow at ${appointmentDate.hour}:${appointmentDate.minute.toString().padLeft(2, '0')}. See you soon!',
        type: 'appointment_reminder',
        read: false,
        createdAt: DateTime.now(),
        appointmentId: appointmentId,
      );

      await _notificationService.saveNotification(notification);
      print('✅ NotificationHelper.sendAppointmentReminderNotification: Sent to $customerId');
    } catch (e) {
      print('❌ NotificationHelper.sendAppointmentReminderNotification: Error - $e');
    }
  }

  /// Send admin notification for new booking
  static Future<void> sendAdminNewBookingNotification({
    required String customerId,
    required String customerName,
    required String appointmentId,
    String? serviceName,
    required DateTime appointmentDate,
  }) async {
    try {
      final sName = serviceName ?? 'service';
      final notification = notif_model.Notification(
        id: 'admin_${DateTime.now().millisecondsSinceEpoch}',
        userId: 'admin', // Generic admin user
        title: 'New Appointment Booking',
        message: '$customerName booked $sName on ${appointmentDate.toString().split(' ')[0]}.',
        type: 'admin_new_booking',
        read: false,
        createdAt: DateTime.now(),
        appointmentId: appointmentId,
        metadata: {
          'customerId': customerId,
          'customerName': customerName,
          'serviceName': serviceName,
          'appointmentDate': appointmentDate.toIso8601String(),
        },
      );

      await _notificationService.saveAdminNotification(notification);
      print('✅ NotificationHelper.sendAdminNewBookingNotification: Sent');
    } catch (e) {
      print('❌ NotificationHelper.sendAdminNewBookingNotification: Error - $e');
    }
  }

  /// Send admin notification for appointment cancellation
  static Future<void> sendAdminCancellationNotification({
    required String customerId,
    required String customerName,
    required String appointmentId,
    String? serviceName,
    required String? reason,
  }) async {
    try {
      final sName = serviceName ?? 'service';
      final notification = notif_model.Notification(
        id: 'admin_${DateTime.now().millisecondsSinceEpoch}',
        userId: 'admin',
        title: 'Appointment Cancelled',
        message: '$customerName cancelled their $sName appointment.' + (reason != null ? ' Reason: $reason' : ''),
        type: 'admin_cancellation',
        read: false,
        createdAt: DateTime.now(),
        appointmentId: appointmentId,
      );

      await _notificationService.saveAdminNotification(notification);
      print('✅ NotificationHelper.sendAdminCancellationNotification: Sent');
    } catch (e) {
      print('❌ NotificationHelper.sendAdminCancellationNotification: Error - $e');
    }
  }

  /// Send notification when customer requests reschedule
  static Future<void> sendAppointmentRescheduleRequestNotification({
    required String customerId,
    required String appointmentId,
    String? serviceName,
    required DateTime newDateTime,
  }) async {
    try {
      final sName = serviceName ?? 'service';
      final notification = notif_model.Notification(
        id: '${customerId}_${DateTime.now().millisecondsSinceEpoch}',
        userId: customerId,
        title: 'Reschedule Request Sent',
        message: 'Your request to reschedule $sName to ${newDateTime.toString().split(' ')[0]} has been sent to the salon for approval.',
        type: 'appointment_reschedule_request',
        read: false,
        createdAt: DateTime.now(),
        appointmentId: appointmentId,
        metadata: {
          'newDateTime': newDateTime.toIso8601String(),
        },
      );

      await _notificationService.saveNotification(notification);
      print('✅ NotificationHelper.sendAppointmentRescheduleRequestNotification: Sent to $customerId');
    } catch (e) {
      print('❌ NotificationHelper.sendAppointmentRescheduleRequestNotification: Error - $e');
    }
  }

  /// Send notification when customer requests cancellation
  static Future<void> sendAppointmentCancellationRequestNotification({
    required String customerId,
    required String appointmentId,
    String? serviceName,
  }) async {
    try {
      final sName = serviceName ?? 'service';
      final notification = notif_model.Notification(
        id: '${customerId}_${DateTime.now().millisecondsSinceEpoch}',
        userId: customerId,
        title: 'Cancellation Request Sent',
        message: 'Your request to cancel $sName appointment has been sent to the salon for approval.',
        type: 'appointment_cancellation_request',
        read: false,
        createdAt: DateTime.now(),
        appointmentId: appointmentId,
      );

      await _notificationService.saveNotification(notification);
      print('✅ NotificationHelper.sendAppointmentCancellationRequestNotification: Sent to $customerId');
    } catch (e) {
      print('❌ NotificationHelper.sendAppointmentCancellationRequestNotification: Error - $e');
    }
  }

  /// Send admin notification for reschedule request
  static Future<void> sendAdminRescheduleRequestNotification({
    required String customerId,
    required String customerName,
    required String appointmentId,
    String? serviceName,
    required DateTime newDateTime,
  }) async {
    try {
      final sName = serviceName ?? 'service';
      final notification = notif_model.Notification(
        id: 'admin_${DateTime.now().millisecondsSinceEpoch}',
        userId: 'admin',
        title: 'Reschedule Request',
        message: '$customerName requested to reschedule $sName to ${newDateTime.toString().split(' ')[0]}.',
        type: 'admin_reschedule_request',
        read: false,
        createdAt: DateTime.now(),
        appointmentId: appointmentId,
        metadata: {
          'customerId': customerId,
          'customerName': customerName,
          'serviceName': serviceName,
          'newDateTime': newDateTime.toIso8601String(),
        },
      );

      await _notificationService.saveAdminNotification(notification);
      print('✅ NotificationHelper.sendAdminRescheduleRequestNotification: Sent');
    } catch (e) {
      print('❌ NotificationHelper.sendAdminRescheduleRequestNotification: Error - $e');
    }
  }

  /// Send admin notification for cancellation request
  static Future<void> sendAdminCancellationRequestNotification({
    required String customerId,
    required String customerName,
    required String appointmentId,
    String? serviceName,
  }) async {
    try {
      final sName = serviceName ?? 'service';
      final notification = notif_model.Notification(
        id: 'admin_${DateTime.now().millisecondsSinceEpoch}',
        userId: 'admin',
        title: 'Cancellation Request',
        message: '$customerName requested to cancel their $sName appointment.',
        type: 'admin_cancellation_request',
        read: false,
        createdAt: DateTime.now(),
        appointmentId: appointmentId,
        metadata: {
          'customerId': customerId,
          'customerName': customerName,
          'serviceName': serviceName,
        },
      );

      await _notificationService.saveAdminNotification(notification);
      print('✅ NotificationHelper.sendAdminCancellationRequestNotification: Sent');
    } catch (e) {
      print('❌ NotificationHelper.sendAdminCancellationRequestNotification: Error - $e');
    }
  }
}
