import '../repositories/user_appointment_repository.dart';
import '../entities/appointment.dart';

class BookAppointmentUseCase {
  final UserAppointmentRepository _repository;
  BookAppointmentUseCase(this._repository);
  Future<void> execute(Appointment appointment) async {
    await _repository.bookAppointment(appointment);
  }
}
