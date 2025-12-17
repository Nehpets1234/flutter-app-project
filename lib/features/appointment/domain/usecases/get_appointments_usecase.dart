import '../repositories/appointment_repository.dart';
import '../entities/appointment.dart';

class GetAppointmentsUseCase {
  final AppointmentRepository repository;

  GetAppointmentsUseCase(this.repository);

  Future<List<Appointment>> execute() async {
    return repository.getAllAppointments();
  }
}