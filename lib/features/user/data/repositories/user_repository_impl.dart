import '../../../../models/user.dart' as ui;
import '../../domain/repositories/user_repository.dart';
import '../datasources/customer_firebase_datasource.dart';
import '../../domain/entities/user.dart' as domain;

class UserRepositoryImpl implements UserRepository {
  final CustomerFirebaseDataSource dataSource;

  UserRepositoryImpl(this.dataSource);

  @override
  Future<ui.User?> getUserById(String id) async {
    final domain.User? du = await dataSource.getCustomerById(id);
    if (du == null) return null;
    return ui.User(
      id: du.id,
      name: du.name,
      email: du.email,
      phone: du.phone,
      isAdmin: du.isAdmin,
    );
  }

  @override
  Future<void> updateUser(ui.User user) async {
    final domain.User du = domain.User(
      id: user.id,
      name: user.name,
      email: user.email,
      phone: user.phone,
      profileImage: null,
      isAdmin: user.isAdmin,
    );
    return await dataSource.updateCustomer(du);
  }
}