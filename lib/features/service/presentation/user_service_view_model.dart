import 'package:flutter/material.dart';
import '../domain/repositories/user_service_repository.dart';
import '../domain/entities/service.dart';

class UserServiceViewModel with ChangeNotifier {
  final UserServiceRepository _serviceRepository;

  List<Service> _services = [];
  bool _isLoading = false;
  String? _error;

  UserServiceViewModel(this._serviceRepository);

  List<Service> get services => _services;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadServices() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _services = await _serviceRepository.getAllServices();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Service? getServiceById(String id) {
    return _services.firstWhere((service) => service.id == id);
  }

  List<Service> getServicesByCategory(String category) {
    return _services.where((service) => service.category == category).toList();
  }

  List<Service> searchServices(String query) {
    if (query.isEmpty) return _services;
    return _services.where((service) =>
      service.name.toLowerCase().contains(query.toLowerCase()) ||
      service.description.toLowerCase().contains(query.toLowerCase()) ||
      service.category.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  List<String> getCategories() {
    return _services.map((service) => service.category).toSet().toList();
  }

  Service? getCheapestService() {
    if (_services.isEmpty) return null;
    return _services.reduce((a, b) => a.price < b.price ? a : b);
  }

  Service? getMostExpensiveService() {
    if (_services.isEmpty) return null;
    return _services.reduce((a, b) => a.price > b.price ? a : b);
  }
}