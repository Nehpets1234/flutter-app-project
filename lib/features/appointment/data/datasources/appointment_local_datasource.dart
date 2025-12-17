import '../../domain/entities/appointment.dart';

abstract class AppointmentLocalDataSource {
  Future<List<Appointment>> getAllAppointments();
  Future<Appointment?> getAppointmentById(String id);
  Future<List<Appointment>> getAppointmentsByDate(DateTime date);
  Future<List<Appointment>> getAppointmentsByStatus(AppointmentStatus status);
  Future<void> createAppointment(Appointment appointment);
  Future<void> updateAppointment(Appointment appointment);
  Future<void> deleteAppointment(String id);
  Future<void> updateAppointmentStatus(String id, AppointmentStatus status);
}

class AppointmentLocalDataSourceImpl implements AppointmentLocalDataSource {
  // Mock data - in real app, this would come from database/API
  final List<Appointment> _mockAppointments = [
    Appointment(
      id: '1',
      customerId: 'user1',
      serviceId: '1',
      staffId: '1',
      dateTime: DateTime.now().add(const Duration(hours: 2)),
      duration: 45,
      totalPrice: 35.0,
      status: AppointmentStatus.confirmed,
    ),
    Appointment(
      id: '2',
      customerId: 'user2',
      serviceId: '3',
      staffId: '2',
      dateTime: DateTime.now().add(const Duration(hours: 4)),
      duration: 30,
      totalPrice: 20.0,
      status: AppointmentStatus.pending,
    ),
    Appointment(
      id: '3',
      customerId: 'user3',
      serviceId: '2',
      staffId: '1',
      dateTime: DateTime.now().add(const Duration(hours: 6)),
      duration: 120,
      totalPrice: 85.0,
      status: AppointmentStatus.confirmed,
    ),
  ];

  @override
  Future<List<Appointment>> getAllAppointments() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    return List.from(_mockAppointments);
  }

  @override
  Future<Appointment?> getAppointmentById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _mockAppointments.firstWhere((appointment) => appointment.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Appointment>> getAppointmentsByDate(DateTime date) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockAppointments.where((appointment) =>
      appointment.dateTime.year == date.year &&
      appointment.dateTime.month == date.month &&
      appointment.dateTime.day == date.day
    ).toList();
  }

  @override
  Future<List<Appointment>> getAppointmentsByStatus(AppointmentStatus status) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockAppointments.where((appointment) => appointment.status == status).toList();
  }

  @override
  Future<void> createAppointment(Appointment appointment) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockAppointments.add(appointment);
  }

  @override
  Future<void> updateAppointment(Appointment appointment) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _mockAppointments.indexWhere((a) => a.id == appointment.id);
    if (index != -1) {
      _mockAppointments[index] = appointment;
    }
  }

  @override
  Future<void> deleteAppointment(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockAppointments.removeWhere((appointment) => appointment.id == id);
  }

  @override
  Future<void> updateAppointmentStatus(String id, AppointmentStatus status) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _mockAppointments.indexWhere((appointment) => appointment.id == id);
    if (index != -1) {
      _mockAppointments[index] = _mockAppointments[index].copyWith(status: status);
    }
  }
}