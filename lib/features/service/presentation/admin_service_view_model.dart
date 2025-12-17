import 'package:flutter/material.dart';
import '../domain/usecases/get_all_services_usecase.dart';
import '../domain/usecases/create_service_usecase.dart';
import '../domain/usecases/update_service_usecase.dart';
import '../domain/usecases/delete_service_usecase.dart';
import '../domain/entities/service.dart';

class AdminServiceViewModel with ChangeNotifier {
  final GetAllServicesUseCase _getAllServicesUseCase;
  final CreateServiceUseCase _createServiceUseCase;
  final UpdateServiceUseCase _updateServiceUseCase;
  final DeleteServiceUseCase _deleteServiceUseCase;

  List<Service> _services = [];
  bool _isLoading = false;
  String? _error;

  AdminServiceViewModel(
    this._getAllServicesUseCase,
    this._createServiceUseCase,
    this._updateServiceUseCase,
    this._deleteServiceUseCase,
  );

  List<Service> get services => _services;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadServices() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _services = await _getAllServicesUseCase.execute();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addService(Service newService) async {
    try {
      await _createServiceUseCase.execute(newService);
      await loadServices(); // Reload the list
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateService(Service updatedService) async {
    try {
      await _updateServiceUseCase.execute(updatedService);
      await loadServices(); // Reload the list
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteService(String serviceId) async {
    try {
      await _deleteServiceUseCase.execute(serviceId);
      await loadServices(); // Reload the list
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Service? getServiceById(String id) {
    final matchingServices = _services.where((service) => service.id == id);
    return matchingServices.isNotEmpty ? matchingServices.first : null;
  }

  List<Service> getServicesByCategory(String category) {
    return _services.where((service) => service.category == category).toList();
  }

  double getTotalRevenue() {
    return _services.fold(0.0, (sum, service) => sum + service.price);
  }
}