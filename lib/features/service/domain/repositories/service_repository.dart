import '../entities/service.dart';

abstract class ServiceRepository {
  Future<List<Service>> getAllServices();
  Future<Service?> getServiceById(String id);
  Future<void> createService(Service service);
  Future<void> updateService(Service service);
  Future<void> deleteService(String id);
}