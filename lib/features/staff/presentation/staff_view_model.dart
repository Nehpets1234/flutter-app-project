import 'package:flutter/material.dart';
import '../domain/usecases/get_all_staff_usecase.dart';
import '../domain/usecases/create_staff_usecase.dart';
import '../domain/usecases/update_staff_usecase.dart';
import '../domain/usecases/delete_staff_usecase.dart';
import '../domain/entities/staff.dart';

class StaffViewModel with ChangeNotifier {
  final GetAllStaffUseCase _getAllStaffUseCase;
  final CreateStaffUseCase _createStaffUseCase;
  final UpdateStaffUseCase _updateStaffUseCase;
  final DeleteStaffUseCase _deleteStaffUseCase;

  List<Staff> _staff = [];
  bool _isLoading = false;
  String? _error;

  StaffViewModel(
    this._getAllStaffUseCase,
    this._createStaffUseCase,
    this._updateStaffUseCase,
    this._deleteStaffUseCase,
  );

  List<Staff> get staff => _staff;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadStaff() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _staff = await _getAllStaffUseCase.execute();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addStaff(Staff newStaff) async {
    try {
      await _createStaffUseCase.execute(newStaff);
      await loadStaff(); // Reload the list
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateStaff(Staff updatedStaff) async {
    try {
      await _updateStaffUseCase.execute(updatedStaff);
      await loadStaff(); // Reload the list
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteStaff(String staffId) async {
    try {
      await _deleteStaffUseCase.execute(staffId);
      await loadStaff(); // Reload the list
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Staff? getStaffById(String id) {
    final matches = _staff.where((staff) => staff.id == id);
    return matches.isNotEmpty ? matches.first : null;
  }

  List<Staff> getStaffBySpecialty(String specialty) {
    return _staff.where((staff) => staff.specialty == specialty).toList();
  }
}