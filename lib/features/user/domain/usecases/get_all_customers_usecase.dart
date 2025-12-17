import '../repositories/customer_repository.dart';
import '../entities/user.dart';

class GetAllCustomersUseCase {
  final CustomerRepository repository;

  GetAllCustomersUseCase(this.repository);

  Future<List<User>> execute() async {
    return repository.getAllCustomers();
  }
}