import '../repositories/staff_repository.dart';
import '../entities/staff.dart';

class GetAllStaffUseCase {
  final StaffRepository repository;

  GetAllStaffUseCase(this.repository);

  Future<List<Staff>> execute() async {
    return repository.getAllStaff();
  }
}