import '../../../../models/user.dart';

abstract class CustomerLocalDataSource {
  Future<List<User>> getAllCustomers();
  Future<User?> getCustomerById(String id);
  Future<void> createCustomer(User customer);
  Future<void> updateCustomer(User customer);
  Future<void> deleteCustomer(String id);
}

class CustomerLocalDataSourceImpl implements CustomerLocalDataSource {
  // Mock data - in real app, this would come from database/API
  final List<User> _mockCustomers = [
    User(
      id: '1',
      name: 'John Doe',
      email: 'john.doe@example.com',
      phone: '+1234567890',
      isAdmin: false,
    ),
    User(
      id: '2',
      name: 'Jane Smith',
      email: 'jane.smith@example.com',
      phone: '+1234567891',
      isAdmin: false,
    ),
    User(
      id: '3',
      name: 'Bob Johnson',
      email: 'bob.johnson@example.com',
      phone: '+1234567892',
      isAdmin: false,
    ),
    User(
      id: '4',
      name: 'Alice Brown',
      email: 'alice.brown@example.com',
      phone: '+1234567893',
      isAdmin: false,
    ),
  ];

  @override
  Future<List<User>> getAllCustomers() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    return List.from(_mockCustomers);
  }

  @override
  Future<User?> getCustomerById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _mockCustomers.firstWhere((customer) => customer.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> createCustomer(User customer) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockCustomers.add(customer);
  }

  @override
  Future<void> updateCustomer(User customer) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _mockCustomers.indexWhere((c) => c.id == customer.id);
    if (index != -1) {
      _mockCustomers[index] = customer;
    }
  }

  @override
  Future<void> deleteCustomer(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockCustomers.removeWhere((customer) => customer.id == id);
  }
}