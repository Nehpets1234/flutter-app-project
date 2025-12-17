import '../../domain/repositories/admin_repository.dart';
import '../datasources/admin_firebase_datasource.dart';
import '../../../../models/user.dart' as model;

class AdminRepositoryImpl implements AdminRepository {
  final AdminFirebaseDataSource dataSource;

  AdminRepositoryImpl(this.dataSource);

  @override
  Future<List<model.User>> getAllAdmins() async {
    return await dataSource.getAllAdmins();
  }

  @override
  Future<model.User?> getAdminById(String id) async {
    return await dataSource.getAdminById(id);
  }

  @override
  Future<void> createAdmin(model.User admin) async {
    return await dataSource.createAdmin(admin);
  }

  @override
  Future<void> updateAdmin(model.User admin) async {
    return await dataSource.updateAdmin(admin);
  }

  @override
  Future<void> deleteAdmin(String id) async {
    return await dataSource.deleteAdmin(id);
  }
}