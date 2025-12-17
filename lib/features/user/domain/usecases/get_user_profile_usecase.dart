import '../repositories/user_repository.dart';
import '../../../../models/user.dart';

class GetUserProfileUseCase {
  final UserRepository repository;

  GetUserProfileUseCase(this.repository);

  Future<User?> execute(String userId) async {
    return repository.getUserById(userId);
  }
}