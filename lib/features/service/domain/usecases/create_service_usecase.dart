import '../repositories/service_repository.dart';
import '../entities/service.dart';

class CreateServiceUseCase {
  final ServiceRepository repository;

  CreateServiceUseCase(this.repository);

  Future<void> execute(Service service) async {
    return repository.createService(service);
  }
}