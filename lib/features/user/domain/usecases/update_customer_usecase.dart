import '../repositories/customer_repository.dart';
import '../entities/user.dart';

class UpdateCustomerUseCase {
  final CustomerRepository repository;

  UpdateCustomerUseCase(this.repository);

  Future<void> execute(User customer) async {
    return repository.updateCustomer(customer);
  }
}