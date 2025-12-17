import '../repositories/staff_repository.dart';
import '../entities/staff.dart';

class CreateStaffUseCase {
  final StaffRepository repository;

  CreateStaffUseCase(this.repository);

  Future<void> execute(Staff staff) async {
    return repository.createStaff(staff);
  }
}