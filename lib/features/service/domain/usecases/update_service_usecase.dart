import '../repositories/service_repository.dart';
import '../entities/service.dart';

class UpdateServiceUseCase {
  final ServiceRepository repository;

  UpdateServiceUseCase(this.repository);

  Future<void> execute(Service service) async {
    return repository.updateService(service);
  }
}