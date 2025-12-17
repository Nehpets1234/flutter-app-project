import '../repositories/appointment_repository.dart';
import '../entities/appointment.dart';

class UpdateAppointmentUseCase {
  final AppointmentRepository repository;

  UpdateAppointmentUseCase(this.repository);

  Future<void> execute(Appointment appointment) async {
    return await repository.updateAppointment(appointment);
  }
}