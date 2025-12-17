import '../repositories/user_repository.dart';
import '../../../../models/user.dart';

class UpdateUserProfileUseCase {
  final UserRepository repository;

  UpdateUserProfileUseCase(this.repository);

  Future<void> execute(User user) async {
    return repository.updateUser(user);
  }
}