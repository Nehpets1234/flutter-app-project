import '../repositories/staff_repository.dart';
import '../entities/staff.dart';

class UpdateStaffUseCase {
  final StaffRepository repository;

  UpdateStaffUseCase(this.repository);

  Future<void> execute(Staff staff) async {
    return repository.updateStaff(staff);
  }
}