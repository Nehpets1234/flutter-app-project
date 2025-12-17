import 'package:flutter/material.dart';
import '../features/appointment/domain/repositories/appointment_repository.dart';
import '../features/appointment/domain/usecases/get_appointments_usecase.dart';
import '../features/appointment/domain/usecases/update_appointment_status_usecase.dart';
import '../features/appointment/domain/entities/appointment.dart';

class AppointmentProvider with ChangeNotifier {
  final GetAppointmentsUseCase _getAppointmentsUseCase;
  final UpdateAppointmentStatusUseCase _updateAppointmentStatusUseCase;

  List<Appointment> _appointments = [];
  bool _isLoading = false;

  AppointmentProvider(AppointmentRepository repository)
      : _getAppointmentsUseCase = GetAppointmentsUseCase(repository),
        _updateAppointmentStatusUseCase = UpdateAppointmentStatusUseCase(repository);

  List<Appointment> get appointments => _appointments;
  bool get isLoading => _isLoading;

  Future<void> loadAppointments() async {
    _isLoading = true;
    notifyListeners();

    try {
      _appointments = await _getAppointmentsUseCase.execute();
    } catch (e) {
      // Handle error
      print('Error loading appointments: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateAppointmentStatus(String appointmentId, AppointmentStatus status) async {
    try {
      await _updateAppointmentStatusUseCase.execute(appointmentId, status);
      // Reload appointments after update
      await loadAppointments();
    } catch (e) {
      print('Error updating appointment status: $e');
    }
  }
}