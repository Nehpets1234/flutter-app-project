import '../entities/service.dart';

abstract class UserServiceRepository {
  Future<List<Service>> getAllServices();
  Future<Service?> getServiceById(String id);
}