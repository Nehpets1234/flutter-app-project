import '../../domain/entities/service.dart';
import '../../domain/repositories/user_service_repository.dart';
import '../datasources/service_firebase_datasource.dart';

class UserServiceRepositoryImpl implements UserServiceRepository {
  final ServiceFirebaseDataSource dataSource;

  UserServiceRepositoryImpl(this.dataSource);

  @override
  Future<List<Service>> getAllServices() async {
    return await dataSource.getAllServices();
  }

  @override
  Future<Service?> getServiceById(String id) async {
    return await dataSource.getServiceById(id);
  }
}