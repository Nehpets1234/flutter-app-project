import '../repositories/appointment_repository.dart';
import '../entities/appointment.dart';

class GetMonthlyRevenueUseCase {
  final AppointmentRepository repository;

  GetMonthlyRevenueUseCase(this.repository);

  Future<double> execute() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 1);

    final allAppointments = await repository.getAllAppointments();
    final monthlyAppointments = allAppointments.where((appointment) =>
      appointment.dateTime.isAfter(startOfMonth) &&
      appointment.dateTime.isBefore(endOfMonth) &&
      appointment.status != AppointmentStatus.cancelled
    ).toList();

    return monthlyAppointments.fold<double>(0.0, (sum, appointment) => sum + appointment.totalPrice);
  }
}