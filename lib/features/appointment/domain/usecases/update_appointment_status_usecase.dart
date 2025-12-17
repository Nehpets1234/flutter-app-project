import '../repositories/appointment_repository.dart';
import '../entities/appointment.dart';

class UpdateAppointmentStatusUseCase {
  final AppointmentRepository repository;

  UpdateAppointmentStatusUseCase(this.repository);

  Future<void> execute(String appointmentId, AppointmentStatus status) async {
    return await repository.updateAppointmentStatus(appointmentId, status);
  }
}