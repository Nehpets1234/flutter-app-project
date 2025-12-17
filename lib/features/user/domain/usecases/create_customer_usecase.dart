import '../repositories/customer_repository.dart';
import '../entities/user.dart';

class CreateCustomerUseCase {
  final CustomerRepository repository;

  CreateCustomerUseCase(this.repository);

  Future<void> execute(User customer) async {
    return repository.createCustomer(customer);
  }
}