import 'package:flutter/material.dart';
import '../domain/usecases/get_user_profile_usecase.dart';
import '../domain/usecases/update_user_profile_usecase.dart';
import '../../../models/user.dart';

class UserProfileViewModel with ChangeNotifier {
  final GetUserProfileUseCase _getUserProfileUseCase;
  final UpdateUserProfileUseCase _updateUserProfileUseCase;

  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  UserProfileViewModel(
    this._getUserProfileUseCase,
    this._updateUserProfileUseCase,
  );

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadUserProfile(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentUser = await _getUserProfileUseCase.execute(userId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile(User updatedUser) async {
    try {
      await _updateUserProfileUseCase.execute(updatedUser);
      _currentUser = updatedUser;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  bool get isAdmin => _currentUser?.isAdmin ?? false;
  String get displayName => _currentUser?.name ?? 'Guest';
  String get email => _currentUser?.email ?? '';
  String get phone => _currentUser?.phone ?? '';
}