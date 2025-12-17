import '../repositories/appointment_repository.dart';
import '../entities/appointment.dart';

class GetPendingAppointmentsCountUseCase {
  final AppointmentRepository repository;

  GetPendingAppointmentsCountUseCase(this.repository);

  Future<int> execute() async {
    final pendingAppointments = await repository.getAppointmentsByStatus(AppointmentStatus.pending);
    return pendingAppointments.length;
  }
}