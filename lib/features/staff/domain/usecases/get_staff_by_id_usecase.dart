import '../repositories/staff_repository.dart';
import '../entities/staff.dart';

class GetStaffByIdUseCase {
  final StaffRepository repository;

  GetStaffByIdUseCase(this.repository);

  Future<Staff?> execute(String id) async {
    return repository.getStaffById(id);
  }
}