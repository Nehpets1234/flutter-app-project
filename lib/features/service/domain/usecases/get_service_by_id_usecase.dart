import '../repositories/service_repository.dart';
import '../entities/service.dart';

class GetServiceByIdUseCase {
  final ServiceRepository repository;

  GetServiceByIdUseCase(this.repository);

  Future<Service?> execute(String id) async {
    return repository.getServiceById(id);
  }
}