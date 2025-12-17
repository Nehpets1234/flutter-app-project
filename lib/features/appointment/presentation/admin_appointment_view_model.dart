import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';
import '../domain/repositories/appointment_repository.dart';
import '../domain/usecases/get_appointments_usecase.dart';
import '../domain/usecases/update_appointment_status_usecase.dart';
import '../domain/usecases/update_appointment_usecase.dart';
import '../domain/entities/appointment.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../utils/notification_helper.dart';

class AdminAppointmentViewModel with ChangeNotifier {
  final GetAppointmentsUseCase _getAppointmentsUseCase;
  final UpdateAppointmentStatusUseCase _updateAppointmentStatusUseCase;
  final UpdateAppointmentUseCase _updateAppointmentUseCase;
  final AppointmentRepository _repository;

  List<Appointment> _appointments = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription<QuerySnapshot>? _appointmentStreamSubscription;

  AdminAppointmentViewModel(AppointmentRepository repository)
      : _getAppointmentsUseCase = GetAppointmentsUseCase(repository),
        _updateAppointmentStatusUseCase = UpdateAppointmentStatusUseCase(repository),
        _updateAppointmentUseCase = UpdateAppointmentUseCase(repository),
        _repository = repository;

  List<Appointment> get appointments => _appointments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  @override
  void dispose() {
    debugPrint('👨‍💼 AdminAppointmentViewModel.dispose: Closing appointment stream subscription');
    _appointmentStreamSubscription?.cancel();
    super.dispose();
  }

  /// Initialize real-time listening to appointment changes
  void startListeningToAppointments() {
    debugPrint('👨‍💼 AdminAppointmentViewModel.startListeningToAppointments: Starting real-time listener');
    final firestore = FirebaseFirestore.instance;
    
    _appointmentStreamSubscription = firestore
        .collection('appointments')
        .snapshots()
        .listen((snapshot) async {
          try {
            debugPrint('👨‍💼 AdminAppointmentViewModel: Received ${snapshot.docs.length} appointments from stream');
            
            final mainAppointments = <Appointment>[];
            for (var doc in snapshot.docs) {
              try {
                final appointment = Appointment.fromJson(doc.data());
                mainAppointments.add(appointment);
              } catch (e) {
                debugPrint('⚠️ AdminAppointmentViewModel: Failed to parse appointment ${doc.id} - $e');
              }
            }

            // Fetch user subcollection appointments to merge status overrides
            final subcollectionAppointments = <Appointment>[];
            try {
              final usersSnapshot = await firestore.collection('users').get();
              for (var userDoc in usersSnapshot.docs) {
                try {
                  final appointmentsSnapshot = await userDoc.reference.collection('appointments').get();
                  for (var apptDoc in appointmentsSnapshot.docs) {
                    try {
                      final appointment = Appointment.fromJson(apptDoc.data());
                      subcollectionAppointments.add(appointment);
                    } catch (e) {
                      debugPrint('⚠️ AdminAppointmentViewModel: Failed to parse user appointment ${apptDoc.id} - $e');
                    }
                  }
                } catch (e) {
                  debugPrint('⚠️ AdminAppointmentViewModel: Error loading appointments for user ${userDoc.id} - $e');
                }
              }
            } catch (e) {
              debugPrint('⚠️ AdminAppointmentViewModel: Error loading user subcollections - $e');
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

            _appointments = allAppointments.values.toList();
            _error = null;
            debugPrint('✅ AdminAppointmentViewModel: Real-time update received - ${_appointments.length} total appointments');
            notifyListeners();
          } catch (e) {
            _error = e.toString();
            debugPrint('❌ AdminAppointmentViewModel: Error processing real-time update - $e');
            notifyListeners();
          }
        }, onError: (e) {
          _error = e.toString();
          debugPrint('❌ AdminAppointmentViewModel.startListeningToAppointments: Stream error - $e');
          notifyListeners();
        });
  }

  Future<void> loadAppointments() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('👨‍💼 AdminAppointmentViewModel.loadAppointments: Loading all appointments');
      _appointments = await _getAppointmentsUseCase.execute();
      debugPrint('✅ AdminAppointmentViewModel.loadAppointments: Loaded ${_appointments.length} appointments');
      for (var appt in _appointments) {
        debugPrint('   - ${appt.id}: ${appt.status} (Customer: ${appt.customerId})');
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ AdminAppointmentViewModel.loadAppointments: Error - $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateAppointmentStatus(String appointmentId, AppointmentStatus status) async {
    try {
      debugPrint('👨‍💼 AdminAppointmentViewModel.updateAppointmentStatus: Updating $appointmentId to $status');
      await _updateAppointmentStatusUseCase.execute(appointmentId, status);

      // Get appointment details for notification
      final firestore = FirebaseFirestore.instance;
      final appointmentDoc = await firestore.collection('appointments').doc(appointmentId).get();
      final appointment = Appointment.fromJson(appointmentDoc.data() as Map<String, dynamic>);

      // Send appropriate notification based on status
      if (status == AppointmentStatus.confirmed) {
        await NotificationHelper.sendAppointmentConfirmedNotification(
          customerId: appointment.customerId,
          appointmentId: appointmentId,
          serviceName: appointment.serviceName,
          appointmentDate: appointment.dateTime,
        );
      } else if (status == AppointmentStatus.cancelled) {
        // Get customer name for admin notification
        final customerDoc = await firestore.collection('users').doc(appointment.customerId).get();
        final customerName = customerDoc.data()?['name'] as String? ?? 'Customer';

        await NotificationHelper.sendAppointmentCancelledNotification(
          customerId: appointment.customerId,
          appointmentId: appointmentId,
          serviceName: appointment.serviceName,
          reason: 'Cancelled by salon',
        );

        await NotificationHelper.sendAdminCancellationNotification(
          customerId: appointment.customerId,
          customerName: customerName,
          appointmentId: appointmentId,
          serviceName: appointment.serviceName,
          reason: 'Admin cancelled',
        );
      }


      // Reload appointments after update
      await loadAppointments();
    } catch (e) {
      _error = e.toString();

      notifyListeners();
    }
  }

  Future<void> updateAppointment(Appointment appointment) async {
    try {
      await _updateAppointmentUseCase.execute(appointment);
      // Reload appointments after update
      await loadAppointments();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<bool> deleteAppointment(String appointmentId) async {
    try {
      debugPrint('👨‍💼 AdminAppointmentViewModel.deleteAppointment: Deleting $appointmentId');

      // Fetch appointment first so we can notify the customer after deletion
      Appointment? appointment;
      try {
        appointment = await _repository.getAppointmentById(appointmentId);
      } catch (e) {
        debugPrint('⚠️ AdminAppointmentViewModel.deleteAppointment: Could not fetch appointment details - $e');
      }

      await _repository.deleteAppointment(appointmentId);

      // Notify customer if we have details
      if (appointment != null) {
        await NotificationHelper.sendAppointmentCancelledNotification(
          customerId: appointment.customerId,
          appointmentId: appointmentId,
          serviceName: appointment.serviceName,
          reason: 'Deleted by salon',
        );
      }

      // Refresh
      await loadAppointments();
      debugPrint('✅ AdminAppointmentViewModel.deleteAppointment: Deleted $appointmentId');
      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ AdminAppointmentViewModel.deleteAppointment: Error - $e');
      notifyListeners();
      return false;
    }
  }

  List<Appointment> getAppointmentsByStatus(AppointmentStatus status) {
    return _appointments.where((appointment) => appointment.status == status).toList();
  }

  Map<AppointmentStatus, int> getAppointmentStats() {
    final stats = <AppointmentStatus, int>{};
    for (final appointment in _appointments) {
      stats[appointment.status] = (stats[appointment.status] ?? 0) + 1;
    }
    return stats;
  }
}