import '../../../../models/user.dart' as model;

abstract class AdminRepository {
  Future<List<model.User>> getAllAdmins();
  Future<model.User?> getAdminById(String id);
  Future<void> createAdmin(model.User admin);
  Future<void> updateAdmin(model.User admin);
  Future<void> deleteAdmin(String id);
}