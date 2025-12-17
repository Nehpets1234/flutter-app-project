import 'package:flutter/material.dart';
import '../domain/usecases/get_all_customers_usecase.dart';
import '../domain/usecases/get_customer_by_id_usecase.dart';
import '../domain/usecases/create_customer_usecase.dart';
import '../domain/usecases/update_customer_usecase.dart';
import '../domain/usecases/delete_customer_usecase.dart';
import '../domain/entities/user.dart';

class CustomerViewModel with ChangeNotifier {
  final GetAllCustomersUseCase _getAllCustomersUseCase;
  final GetCustomerByIdUseCase _getCustomerByIdUseCase;
  final CreateCustomerUseCase _createCustomerUseCase;
  final UpdateCustomerUseCase _updateCustomerUseCase;
  final DeleteCustomerUseCase _deleteCustomerUseCase;

  List<User> _customers = [];
  bool _isLoading = false;
  String? _error;

  CustomerViewModel(
    this._getAllCustomersUseCase,
    this._getCustomerByIdUseCase,
    this._createCustomerUseCase,
    this._updateCustomerUseCase,
    this._deleteCustomerUseCase,
  );

  List<User> get customers => _customers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadCustomers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _customers = await _getAllCustomersUseCase.execute();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addCustomer(User newCustomer) async {
    try {
      await _createCustomerUseCase.execute(newCustomer);
      await loadCustomers(); // Reload the list
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateCustomer(User updatedCustomer) async {
    try {
      await _updateCustomerUseCase.execute(updatedCustomer);
      await loadCustomers(); // Reload the list
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCustomer(String customerId) async {
    try {
      await _deleteCustomerUseCase.execute(customerId);
      await loadCustomers(); // Reload the list
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<User?> getCustomerById(String id) async {
    return await _getCustomerByIdUseCase.execute(id);
  }

  List<User> searchCustomers(String query) {
    if (query.isEmpty) return _customers;
    return _customers.where((customer) =>
      customer.name.toLowerCase().contains(query.toLowerCase()) ||
      customer.email.toLowerCase().contains(query.toLowerCase()) ||
      customer.phone.contains(query)
    ).toList();
  }

  int get totalCustomers => _customers.length;
  int get activeCustomers => _customers.where((customer) => !customer.isAdmin).length;
}