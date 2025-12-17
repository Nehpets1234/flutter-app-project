import '../repositories/admin_repository.dart';
import '../../../../models/user.dart' as model;

class CreateAdminUseCase {
  final AdminRepository repository;

  CreateAdminUseCase(this.repository);

  Future<void> execute(model.User admin) async {
    return repository.createAdmin(admin as dynamic);
  }
}