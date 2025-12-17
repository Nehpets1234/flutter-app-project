import '../repositories/staff_repository.dart';

class DeleteStaffUseCase {
  final StaffRepository repository;

  DeleteStaffUseCase(this.repository);

  Future<void> execute(String id) async {
    return repository.deleteStaff(id);
  }
}