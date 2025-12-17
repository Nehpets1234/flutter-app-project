import '../repositories/service_repository.dart';

class DeleteServiceUseCase {
  final ServiceRepository repository;

  DeleteServiceUseCase(this.repository);

  Future<void> execute(String id) async {
    return repository.deleteService(id);
  }
}