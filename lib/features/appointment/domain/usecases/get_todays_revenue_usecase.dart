import '../repositories/appointment_repository.dart';
import '../entities/appointment.dart';

class GetTodaysRevenueUseCase {
  final AppointmentRepository repository;

  GetTodaysRevenueUseCase(this.repository);

  Future<double> execute() async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final allAppointments = await repository.getAllAppointments();
    final todaysAppointments = allAppointments.where((appointment) =>
      appointment.dateTime.isAfter(startOfDay) &&
      appointment.dateTime.isBefore(endOfDay) &&
      appointment.status != AppointmentStatus.cancelled
    ).toList();

    return todaysAppointments.fold<double>(0.0, (sum, appointment) => sum + appointment.totalPrice);
  }
}