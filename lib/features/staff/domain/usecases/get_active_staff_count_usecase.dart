import '../repositories/staff_repository.dart';

class GetActiveStaffCountUseCase {
  final StaffRepository repository;

  GetActiveStaffCountUseCase(this.repository);

  Future<int> execute() async {
    final allStaff = await repository.getAllStaff();
    return allStaff.where((staff) => staff.isAvailable).length;
  }
}