import '../../domain/entities/appointment.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../datasources/appointment_firebase_datasource.dart';

class AppointmentRepositoryImpl implements AppointmentRepository {
  final AppointmentFirebaseDataSource dataSource;

  AppointmentRepositoryImpl(this.dataSource);

  @override
  Future<List<Appointment>> getAllAppointments() async {
    return await dataSource.getAllAppointments();
  }

  @override
  Future<Appointment?> getAppointmentById(String id) async {
    return await dataSource.getAppointmentById(id);
  }

  @override
  Future<List<Appointment>> getAppointmentsByDate(DateTime date) async {
    return await dataSource.getAppointmentsByDate(date);
  }

  @override
  Future<List<Appointment>> getAppointmentsByStatus(AppointmentStatus status) async {
    return await dataSource.getAppointmentsByStatus(status);
  }

  @override
  Future<void> createAppointment(Appointment appointment) async {
    return await dataSource.createAppointment(appointment);
  }

  @override
  Future<void> updateAppointment(Appointment appointment) async {
    return await dataSource.updateAppointment(appointment);
  }

  @override
  Future<void> deleteAppointment(String id) async {
    return await dataSource.deleteAppointment(id);
  }

  @override
  Future<void> updateAppointmentStatus(String id, AppointmentStatus status) async {
    return await dataSource.updateAppointmentStatus(id, status);
  }
}