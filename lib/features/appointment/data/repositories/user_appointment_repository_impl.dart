import '../../domain/repositories/user_appointment_repository.dart';
import '../../domain/entities/appointment.dart';
import '../datasources/appointment_firebase_datasource.dart';

class UserAppointmentRepositoryImpl implements UserAppointmentRepository {
  final AppointmentFirebaseDataSource _datasource;
  UserAppointmentRepositoryImpl(this._datasource);

  @override
  Future<void> bookAppointment(Appointment appointment) async {
    await _datasource.createAppointment(appointment);
  }

  @override
  Future<List<Appointment>> getUserAppointments(String userId) async {
    // Return appointments for user from main collection and subcollection
    final all = await _datasource.getAllAppointments();
    return all.where((a) => a.customerId == userId).toList();
  }

  @override
  Future<void> deleteAppointment(String appointmentId, String userId) async {
    await _datasource.deleteAppointment(appointmentId);
  }

  @override
  Future<void> updateAppointment(Appointment appointment, String userId) async {
    await _datasource.updateAppointment(appointment);
  }

  @override
  Future<void> cancelAppointment(String appointmentId, String userId) async {
    await _datasource.updateAppointmentStatus(appointmentId, AppointmentStatus.cancelled);
  }
}
