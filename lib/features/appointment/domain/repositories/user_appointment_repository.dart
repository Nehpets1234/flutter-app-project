import '../entities/appointment.dart';

abstract class UserAppointmentRepository {
  Future<void> bookAppointment(Appointment appointment);
  Future<List<Appointment>> getUserAppointments(String userId);
  Future<void> deleteAppointment(String appointmentId, String userId);
  Future<void> updateAppointment(Appointment appointment, String userId);
  Future<void> cancelAppointment(String appointmentId, String userId);
}
