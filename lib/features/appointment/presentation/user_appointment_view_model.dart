import 'dart:async';

import 'package:flutter/material.dart';
import '../domain/entities/appointment.dart';
import '../domain/repositories/user_appointment_repository.dart';

class UserAppointmentViewModel with ChangeNotifier {
  final UserAppointmentRepository _repo;
  StreamSubscription? _sub;
  final List<Appointment> _appointments = [];

  UserAppointmentViewModel(this._repo);

  Future<void> startListeningToAppointments(String userId) async {
    try {
      final list = await _repo.getUserAppointments(userId);
      _appointments.clear();
      _appointments.addAll(list);
      notifyListeners();
    } catch (_) {}
  }

  void stopListening() {
    try {
      _sub?.cancel();
      _sub = null;
    } catch (_) {}
  }

  List<Appointment> getUpcomingAppointments() {
    final now = DateTime.now();
    return _appointments.where((a) => a.dateTime.isAfter(now)).toList();
  }

  List<Appointment> getPastAppointments() {
    final now = DateTime.now();
    return _appointments.where((a) => a.dateTime.isBefore(now)).toList();
  }

  Future<bool> bookAppointment(Map<String, dynamic> appointmentData) async {
    try {
      print('📅 UserAppointmentViewModel.bookAppointment: Starting...');
      
      // Create appointment from data
      final appointment = Appointment(
        id: 'appt_${DateTime.now().millisecondsSinceEpoch}',
        customerId: appointmentData['customerId'] as String,
        serviceId: appointmentData['serviceId'] as String,
        staffId: appointmentData['staffId'] as String,
        dateTime: appointmentData['dateTime'] as DateTime,
        duration: appointmentData['duration'] as int,
        totalPrice: (appointmentData['totalPrice'] as num).toDouble(),
        serviceName: appointmentData['serviceName'] as String?,
        staffName: appointmentData['staffName'] as String?,
      );

      // Save to repository
      await _repo.bookAppointment(appointment);
      print('✅ UserAppointmentViewModel.bookAppointment: Appointment saved successfully');
      
      // Reload appointments
      await startListeningToAppointments(appointmentData['customerId'] as String);
      print('✅ UserAppointmentViewModel.bookAppointment: Appointments reloaded - count: ${_appointments.length}');
      
      return true;
    } catch (e) {
      print('❌ UserAppointmentViewModel.bookAppointment: Error - $e');
      return false;
    }
  }

  Future<bool> rescheduleAppointment(String appointmentId, DateTime newDate, String userId) async {
    try {
      print('📅 UserAppointmentViewModel.rescheduleAppointment: Starting for appointmentId=$appointmentId');
      
      // Get the current appointment
      final appointment = _appointments.firstWhere((a) => a.id == appointmentId);
      
      // Create updated appointment with new date
      // Mark reschedule as pending approval by admin
      final updatedAppointment = appointment.copyWith(
        dateTime: newDate,
        status: AppointmentStatus.pending_reschedule_approval,
      );
      
      // Call repository to update appointment
      await _repo.updateAppointment(updatedAppointment, userId);
      print('✅ UserAppointmentViewModel.rescheduleAppointment: Reschedule requested - pending admin approval');
      
      // Reload appointments to get updated data
      await startListeningToAppointments(userId);
      print('✅ UserAppointmentViewModel.rescheduleAppointment: Appointments reloaded - count: ${_appointments.length}');
      
      return true;
    } catch (e) {
      print('❌ UserAppointmentViewModel.rescheduleAppointment: Error - $e');
      return false;
    }
  }

  Future<bool> cancelAppointment(String appointmentId, String userId) async {
    try {
      print('📅 UserAppointmentViewModel.cancelAppointment: Starting for appointmentId=$appointmentId');
      
      // Call repository to cancel appointment
      await _repo.cancelAppointment(appointmentId, userId);
      print('✅ UserAppointmentViewModel.cancelAppointment: Appointment cancelled successfully');
      
      // Reload appointments to get updated status
      await startListeningToAppointments(userId);
      print('✅ UserAppointmentViewModel.cancelAppointment: Appointments reloaded - count: ${_appointments.length}');
      
      return true;
    } catch (e) {
      print('❌ UserAppointmentViewModel.cancelAppointment: Error - $e');
      return false;
    }
  }

  Future<bool> deleteAppointment(String appointmentId, String userId) async {
    try {
      await _repo.deleteAppointment(appointmentId, userId);
      _appointments.removeWhere((a) => a.id == appointmentId);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }
}
