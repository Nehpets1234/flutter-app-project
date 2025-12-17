import '../../domain/entities/user.dart';
import '../../domain/repositories/customer_repository.dart';
import '../datasources/customer_firebase_datasource.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  final CustomerFirebaseDataSource dataSource;

  CustomerRepositoryImpl(this.dataSource);

  @override
  Future<List<User>> getAllCustomers() async {
    return await dataSource.getAllCustomers();
  }

  @override
  Future<User?> getCustomerById(String id) async {
    return await dataSource.getCustomerById(id);
  }

  @override
  Future<void> createCustomer(User customer) async {
    return await dataSource.createCustomer(customer);
  }

  @override
  Future<void> updateCustomer(User customer) async {
    return await dataSource.updateCustomer(customer);
  }

  @override
  Future<void> deleteCustomer(String id) async {
    return await dataSource.deleteCustomer(id);
  }
}