import '../repositories/customer_repository.dart';
import '../entities/user.dart';

class GetCustomerByIdUseCase {
  final CustomerRepository repository;

  GetCustomerByIdUseCase(this.repository);

  Future<User?> execute(String id) async {
    return repository.getCustomerById(id);
  }
}