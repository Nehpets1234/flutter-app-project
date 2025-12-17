import '../entities/user.dart';

abstract class CustomerRepository {
  Future<List<User>> getAllCustomers();
  Future<User?> getCustomerById(String id);
  Future<void> createCustomer(User customer);
  Future<void> updateCustomer(User customer);
  Future<void> deleteCustomer(String id);
}