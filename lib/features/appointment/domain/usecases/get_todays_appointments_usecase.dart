import '../repositories/appointment_repository.dart';
import '../entities/appointment.dart';

class GetTodaysAppointmentsUseCase {
  final AppointmentRepository repository;

  GetTodaysAppointmentsUseCase(this.repository);

  Future<List<Appointment>> execute() async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final allAppointments = await repository.getAllAppointments();
    return allAppointments.where((appointment) =>
      appointment.dateTime.isAfter(startOfDay) &&
      appointment.dateTime.isBefore(endOfDay)
    ).toList();
  }
}