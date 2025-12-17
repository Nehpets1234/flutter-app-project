import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import '../domain/entities/appointment.dart';
import '../../staff/domain/usecases/get_all_staff_usecase.dart';
import '../../staff/domain/usecases/get_active_staff_count_usecase.dart';
import '../../staff/domain/entities/staff.dart';

class AdminDashboardViewModel extends ChangeNotifier {
  final GetAllStaffUseCase _getAllStaffUseCase;
  final GetActiveStaffCountUseCase _getActiveStaffCountUseCase;

  AdminDashboardViewModel(
    this._getAllStaffUseCase,
    this._getActiveStaffCountUseCase,
  );

  List<Appointment> _todaysAppointments = [];
  double _todaysRevenue = 0.0;
  double _weeklyRevenue = 0.0;
  double _monthlyRevenue = 0.0;
  int _pendingAppointmentsCount = 0;
  List<Staff> _allStaff = [];
  int _activeStaffCount = 0;
  bool _isLoading = false;
  String? _error;
  
  // Firestore listeners for real-time updates
  StreamSubscription? _appointmentsSubscription;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Appointment> get todaysAppointments => _todaysAppointments;
  double get todaysRevenue => _todaysRevenue;
  double get weeklyRevenue => _weeklyRevenue;
  double get monthlyRevenue => _monthlyRevenue;
  int get pendingAppointmentsCount => _pendingAppointmentsCount;
  List<Staff> get allStaff => _allStaff;
  int get activeStaffCount => _activeStaffCount;
  int get totalStaffCount => _allStaff.length;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDashboardData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Load static data once
      final staffResults = await Future.wait([
        _getAllStaffUseCase.execute(),
        _getActiveStaffCountUseCase.execute(),
      ]);

      _allStaff = staffResults[0] as List<Staff>;
      _activeStaffCount = staffResults[1] as int;

      // Set up real-time listener for appointments
      _setupAppointmentsListener();

      // Set up real-time listener for revenue (from appointments)
      _setupRevenueListener();

    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  void _setupAppointmentsListener() {
    // Cancel existing subscriptions
    _appointmentsSubscription?.cancel();

    _appointmentsSubscription = _firestore.collection('appointments').snapshots().listen((mainSnapshot) async {
      try {
        final mainAppointments = <Appointment>[];
        for (var doc in mainSnapshot.docs) {
          try {
            final appointment = Appointment.fromJson(doc.data());
            mainAppointments.add(appointment);
          } catch (e) {
            // Silently skip invalid appointments
          }
        }

        // Fetch user subcollection appointments to merge status overrides
        final subcollectionAppointments = <Appointment>[];
        try {
          final usersSnapshot = await _firestore.collection('users').get();
          for (var userDoc in usersSnapshot.docs) {
            try {
              final appointmentsSnapshot = await userDoc.reference.collection('appointments').get();
              for (var apptDoc in appointmentsSnapshot.docs) {
                try {
                  final appointment = Appointment.fromJson(apptDoc.data());
                  subcollectionAppointments.add(appointment);
                } catch (e) {
                  // Silently skip invalid appointments
                }
              }
            } catch (e) {
              // Skip users with no appointments subcollection
            }
          }
        } catch (e) {
          // Silently skip user subcollection errors
        }

        // Merge and deduplicate by ID
        final allAppointments = <String, Appointment>{};
        for (var appt in mainAppointments) {
          allAppointments[appt.id] = appt;
        }
        // Include all subcollection entries, allowing them to override or add new
        for (var appt in subcollectionAppointments) {
          allAppointments[appt.id] = appt; // Allow override or add new
        }

        final mergedAppointments = allAppointments.values.toList();
        _recalculateMetrics(mergedAppointments);
        notifyListeners();
      } catch (e) {
        // Silently skip listener errors
      }
    });
  }
  
  void _setupRevenueListener() {
    // Revenue is calculated from appointments, so it updates automatically
    // when the appointments listener fires
  }
  
  
  void _recalculateMetrics(List<Appointment> allAppointments) {
    // Use local timezone for date calculations to match user's timezone
    final now = DateTime.now().toLocal();
    final startOfToday = DateTime(now.year, now.month, now.day);
    startOfToday.add(const Duration(days: 1));

    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfMonth = DateTime(now.year, now.month, 1);

    // Today's appointments - check date only (ignore time)
    _todaysAppointments = allAppointments
        .where((apt) {
          final aptDate = DateTime(apt.dateTime.year, apt.dateTime.month, apt.dateTime.day);
          final today = DateTime(now.year, now.month, now.day);
          return aptDate.isAtSameMomentAs(today);
        })
        .toList();

    // Today's revenue
    _todaysRevenue = _todaysAppointments.fold(0.0, (sum, apt) => sum + apt.totalPrice);

    // Weekly revenue
    final weekAppointments = allAppointments
        .where((apt) => apt.dateTime.isAfter(startOfWeek))
        .toList();
    _weeklyRevenue = weekAppointments.fold(0.0, (sum, apt) => sum + apt.totalPrice);

    // Monthly revenue
    final monthAppointments = allAppointments
        .where((apt) => apt.dateTime.isAfter(startOfMonth))
        .toList();
    _monthlyRevenue = monthAppointments.fold(0.0, (sum, apt) => sum + apt.totalPrice);

    // Pending appointments
    _pendingAppointmentsCount = allAppointments
        .where((apt) => apt.status == AppointmentStatus.pending)
        .length;
  }
  
  @override
  void dispose() {
    _appointmentsSubscription?.cancel();
    super.dispose();
  }

  String formatCurrency(double amount) {
    return '₱${amount.toStringAsFixed(0)}';
  }

  String getTodaysAppointmentsCount() {
    return _todaysAppointments.length.toString();
  }

  String getActiveStaffRatio() {
    return '$activeStaffCount/$totalStaffCount';
  }

  String getPendingAppointmentsCount() {
    return _pendingAppointmentsCount.toString();
  }
}