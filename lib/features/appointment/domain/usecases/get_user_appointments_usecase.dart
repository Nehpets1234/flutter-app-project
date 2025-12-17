import '../repositories/user_appointment_repository.dart';
import '../entities/appointment.dart';

class GetUserAppointmentsUseCase {
  final UserAppointmentRepository _repository;
  GetUserAppointmentsUseCase(this._repository);
  Future<List<Appointment>> execute(String userId) async {
    return await _repository.getUserAppointments(userId);
  }
}
