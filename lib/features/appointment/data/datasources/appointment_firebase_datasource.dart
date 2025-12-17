// ignore: unused_import
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/appointment.dart';
import '../../../../models/notification.dart' as notif_model;
import '../../../../utils/notification_service.dart';

abstract class AppointmentFirebaseDataSource {
  Future<List<Appointment>> getAllAppointments();
  Future<List<Appointment>> getUserAppointmentsFromSubcollection(String userId);
  Future<Appointment?> getAppointmentById(String id);
  Future<List<Appointment>> getAppointmentsByDate(DateTime date);
  Future<List<Appointment>> getAppointmentsByStatus(AppointmentStatus status);
  Future<List<Appointment>> getAppointmentsForStaffOnDate(String staffId, DateTime date);
  Future<void> createAppointment(Appointment appointment);
  Future<void> updateAppointment(Appointment appointment);
  Future<void> deleteAppointment(String id);
  Future<void> updateAppointmentStatus(String id, AppointmentStatus status);
}

class AppointmentFirebaseDataSourceImpl
  implements AppointmentFirebaseDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'appointments';

  @override
  Future<List<Appointment>> getAllAppointments() async {
    try {
      // Get appointments from main collection
      List<Appointment> mainAppointments = [];
      try {
        QuerySnapshot snapshot = await _firestore.collection(_collection).get();
        for (var doc in snapshot.docs) {
          try {
            final appt = Appointment.fromJson(
              doc.data() as Map<String, dynamic>,
            );
            mainAppointments.add(appt);
          } catch (parseError) {
            // Silently skip invalid documents
          }
        }
      } catch (e) {
        // Silently skip main collection errors
      }

      // Get appointments from all user subcollections
      List<Appointment> subcollectionAppointments = [];
      try {
        QuerySnapshot usersSnapshot = await _firestore
            .collection('users')
            .get();

        for (var userDoc in usersSnapshot.docs) {
          try {
            QuerySnapshot apptSnapshot = await userDoc.reference
                .collection('appointments')
                .get();

            for (var apptDoc in apptSnapshot.docs) {
              try {
                final appointment = Appointment.fromJson(
                  apptDoc.data() as Map<String, dynamic>,
                );
                subcollectionAppointments.add(appointment);
              } catch (parseError) {
                // Silently skip invalid documents
              }
            }
          } catch (e) {
            // Silently skip subcollection errors
          }
        }
      } catch (e) {
        // Silently skip user subcollection errors
      }

      // Merge and deduplicate by ID
      final allAppointments = <String, Appointment>{};
      for (var appt in mainAppointments) {
        allAppointments[appt.id] = appt;
      }
      // Include all subcollection entries, allowing them to override or add new
      for (var appt in subcollectionAppointments) {
        allAppointments[appt.id] = appt; // Allow override or add new
      }

      final result = allAppointments.values.toList();
      return result;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Appointment>> getUserAppointmentsFromSubcollection(
    String userId,
  ) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('appointments')
          .get();

      final appointments = snapshot.docs
          .map(
            (doc) => Appointment.fromJson(doc.data() as Map<String, dynamic>),
          )
          .toList();

      return appointments;
    } catch (e) {
      return [];
    }
  }

  @override
  Future<Appointment?> getAppointmentById(String id) async {
    DocumentSnapshot doc = await _firestore
        .collection(_collection)
        .doc(id)
        .get();
    if (doc.exists) {
      return Appointment.fromJson(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  @override
  Future<List<Appointment>> getAppointmentsByDate(DateTime date) async {
    DateTime start = DateTime(date.year, date.month, date.day);
    DateTime end = start.add(const Duration(days: 1));
    QuerySnapshot snapshot = await _firestore
        .collection(_collection)
        .where('dateTime', isGreaterThanOrEqualTo: start.toIso8601String())
        .where('dateTime', isLessThan: end.toIso8601String())
        .get();
    return snapshot.docs
        .map((doc) => Appointment.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<Appointment>> getAppointmentsByStatus(
    AppointmentStatus status,
  ) async {
    QuerySnapshot snapshot = await _firestore
        .collection(_collection)
        .where('status', isEqualTo: status.index)
        .get();
    return snapshot.docs
        .map((doc) => Appointment.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> createAppointment(Appointment appointment) async {
    try {
      final jsonData = appointment.toJson();

      // Write to main appointments collection
      await _firestore
          .collection(_collection)
          .doc(appointment.id)
          .set(jsonData);

      // Also write to user's appointments subcollection for faster user-specific queries
      await _firestore
          .collection('users')
          .doc(appointment.customerId)
          .collection('appointments')
          .doc(appointment.id)
          .set(jsonData);

      // Schedule a day-before reminder notification (saved to Firestore for downstream delivery)
      try {
        final notificationService = NotificationService(_firestore);
        final remindAt = appointment.dateTime.subtract(const Duration(days: 1));
        final notif = notif_model.Notification(
          id: '${appointment.id}_reminder',
          userId: appointment.customerId,
          title: 'Upcoming appointment tomorrow',
          message:
              'You have an appointment for ${appointment.serviceName ?? 'your service'} on ${appointment.dateTime.toLocal()} — we will remind you tomorrow.',
          type: 'appointment_reminder',
          read: false,
          createdAt: DateTime.now(),
          appointmentId: appointment.id,
          metadata: {'sendAt': remindAt.toIso8601String(), 'scheduled': true},
        );

        await notificationService.saveNotification(notif);
      } catch (e) {
        // Silently skip reminder scheduling failures
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> updateAppointment(Appointment appointment) async {
    try {
      final jsonData = appointment.toJson();

      // Update main collection
      await _firestore
          .collection(_collection)
          .doc(appointment.id)
          .update(jsonData);

      // Update user subcollection
      await _firestore
          .collection('users')
          .doc(appointment.customerId)
          .collection('appointments')
          .doc(appointment.id)
          .update(jsonData);

      // If this update is a reschedule request, create an admin notification
      try {
        if (appointment.status == AppointmentStatus.pending_reschedule_approval) {
          final notificationService = NotificationService(_firestore);
          final notif = notif_model.Notification(
            id: '${appointment.id}_reschedule_${DateTime.now().millisecondsSinceEpoch}',
            userId: appointment.customerId,
            title: 'Reschedule Request',
            message:
                'Customer ${appointment.customerId} requested to reschedule ${appointment.serviceName ?? 'an appointment'} to ${appointment.dateTime.toLocal()}.',
            type: 'reschedule_request',
            read: false,
            createdAt: DateTime.now(),
            appointmentId: appointment.id,
            metadata: {
              'serviceName': appointment.serviceName,
              'staffName': appointment.staffName,
              'requestedDate': appointment.dateTime.toIso8601String(),
            },
          );

          await notificationService.saveAdminNotification(notif);
        }
      } catch (e) {
        // Ignore notification errors to avoid failing the appointment update
        print('⚠️ Failed to create admin notification for reschedule: $e');
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteAppointment(String id) async {
    try {
      // First get the appointment to find the customerId
      final appointment = await getAppointmentById(id);
      if (appointment == null) {
        // Still try to delete from user subcollections if it exists there
      }

      // Delete from main collection
      await _firestore.collection(_collection).doc(id).delete();

      // If we have the appointment, delete from user subcollection
      if (appointment != null) {
        await _firestore
            .collection('users')
            .doc(appointment.customerId)
            .collection('appointments')
            .doc(id)
            .delete();
        // Silently skip deletion from all user subcollections
      } else {
        // Try to find and delete from all user subcollections (fallback)
        try {
          final usersSnapshot = await _firestore.collection('users').get();
          for (var userDoc in usersSnapshot.docs) {
            try {
              await userDoc.reference.collection('appointments').doc(id).delete();
            } catch (e) {
              // Ignore errors for individual deletes
            }
          }
          print('✅ Attempted deletion from all user subcollections');
        } catch (e) {
          print('⚠️ Failed to delete from user subcollections: $e');
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> updateAppointmentStatus(
    String id,
    AppointmentStatus status,
  ) async {
    try {
      // First get the appointment to find the customerId
      final appointment = await getAppointmentById(id);
      if (appointment == null) {
        throw Exception('Appointment not found: $id');
      }

      // Update main collection
      await _firestore.collection(_collection).doc(id).update({
        'status': status.index,
      });

      // Update user subcollection
      await _firestore
          .collection('users')
          .doc(appointment.customerId)
          .collection('appointments')
          .doc(id)
          .update({'status': status.index});

    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Appointment>> getAppointmentsForStaffOnDate(
    String staffId,
    DateTime date,
  ) async {
    try {
      DateTime start = DateTime(date.year, date.month, date.day);
      DateTime end = start.add(const Duration(days: 1));
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('staffId', isEqualTo: staffId)
          .where('dateTime', isGreaterThanOrEqualTo: start.toIso8601String())
          .where('dateTime', isLessThan: end.toIso8601String())
          .get();
      return snapshot.docs
          .map((doc) => Appointment.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }
}

