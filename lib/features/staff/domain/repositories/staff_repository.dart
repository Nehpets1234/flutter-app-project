import '../entities/staff.dart';

abstract class StaffRepository {
  Future<List<Staff>> getAllStaff();
  Future<Staff?> getStaffById(String id);
  Future<void> createStaff(Staff staff);
  Future<void> updateStaff(Staff staff);
  Future<void> deleteStaff(String id);
}