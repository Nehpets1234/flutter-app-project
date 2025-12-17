import '../../domain/entities/service.dart';
import '../../domain/repositories/service_repository.dart';
import '../datasources/service_firebase_datasource.dart';

class ServiceRepositoryImpl implements ServiceRepository {
  final ServiceFirebaseDataSource dataSource;

  ServiceRepositoryImpl(this.dataSource);

  @override
  Future<List<Service>> getAllServices() async {
    return await dataSource.getAllServices();
  }

  @override
  Future<Service?> getServiceById(String id) async {
    return await dataSource.getServiceById(id);
  }

  @override
  Future<void> createService(Service service) async {
    return await dataSource.createService(service);
  }

  @override
  Future<void> updateService(Service service) async {
    return await dataSource.updateService(service);
  }

  @override
  Future<void> deleteService(String id) async {
    return await dataSource.deleteService(id);
  }
}