import '../repositories/appointment_repository.dart';
import '../entities/appointment.dart';

class GetWeeklyRevenueUseCase {
  final AppointmentRepository repository;

  GetWeeklyRevenueUseCase(this.repository);

  Future<double> execute() async {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeekDate = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    final endOfWeek = startOfWeekDate.add(const Duration(days: 7));

    final allAppointments = await repository.getAllAppointments();
    final weeklyAppointments = allAppointments.where((appointment) =>
      appointment.dateTime.isAfter(startOfWeekDate) &&
      appointment.dateTime.isBefore(endOfWeek) &&
      appointment.status != AppointmentStatus.cancelled
    ).toList();

    return weeklyAppointments.fold<double>(0.0, (sum, appointment) => sum + appointment.totalPrice);
  }
}