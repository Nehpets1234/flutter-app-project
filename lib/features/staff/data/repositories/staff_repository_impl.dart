import '../../domain/entities/staff.dart';
import '../../domain/repositories/staff_repository.dart';
import '../datasources/staff_firebase_datasource.dart';

class StaffRepositoryImpl implements StaffRepository {
  final StaffFirebaseDataSource dataSource;

  StaffRepositoryImpl(this.dataSource);

  @override
  Future<List<Staff>> getAllStaff() async {
    return await dataSource.getAllStaff();
  }

  @override
  Future<Staff?> getStaffById(String id) async {
    return await dataSource.getStaffById(id);
  }

  @override
  Future<void> createStaff(Staff staff) async {
    return await dataSource.createStaff(staff);
  }

  @override
  Future<void> updateStaff(Staff staff) async {
    return await dataSource.updateStaff(staff);
  }

  @override
  Future<void> deleteStaff(String id) async {
    return await dataSource.deleteStaff(id);
  }
}