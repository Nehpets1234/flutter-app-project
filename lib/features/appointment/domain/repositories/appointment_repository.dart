import '../entities/appointment.dart';

abstract class AppointmentRepository {
  Future<List<Appointment>> getAllAppointments();
  Future<Appointment?> getAppointmentById(String id);
  Future<List<Appointment>> getAppointmentsByDate(DateTime date);
  Future<List<Appointment>> getAppointmentsByStatus(AppointmentStatus status);
  Future<void> createAppointment(Appointment appointment);
  Future<void> updateAppointment(Appointment appointment);
  Future<void> deleteAppointment(String id);
  Future<void> updateAppointmentStatus(String id, AppointmentStatus status);
}