import '../../../../models/user.dart';

abstract class UserLocalDataSource {
  Future<User?> getUserById(String id);
  Future<void> updateUser(User user);
}

class UserLocalDataSourceImpl implements UserLocalDataSource {
  // Mock data - in real app, this would come from database/API
  final List<User> _mockUsers = [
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
      id: 'admin',
      name: 'Admin User',
      email: 'admin@example.com',
      phone: '+1234567899',
      isAdmin: true,
    ),
  ];

  @override
  Future<User?> getUserById(String id) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _mockUsers.firstWhere((user) => user.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> updateUser(User user) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _mockUsers.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      _mockUsers[index] = user;
    }
  }
}