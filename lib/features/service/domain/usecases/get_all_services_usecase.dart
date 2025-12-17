import '../repositories/service_repository.dart';
import '../entities/service.dart';

class GetAllServicesUseCase {
  final ServiceRepository repository;

  GetAllServicesUseCase(this.repository);

  Future<List<Service>> execute() async {
    return repository.getAllServices();
  }
}