import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import 'storage_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  AuthProvider() {
    _loadUser();
  }

  void _loadUser() {
    _user = StorageService.getUser();
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Mock validation
    if (email.isEmpty || password.isEmpty) {
      _error = 'Please fill in all fields';
      _isLoading = false;
      notifyListeners();
      return false;
    }
    if (!email.contains('@')) {
      _error = 'Please enter a valid email';
      _isLoading = false;
      notifyListeners();
      return false;
    }
    if (password.length < 6) {
      _error = 'Password must be at least 6 characters';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    // Create mock user
    final user = UserModel(
      id: const Uuid().v4(),
      name: email.split('@')[0].replaceAll('.', ' ').split(' ').map((w) =>
          w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : w).join(' '),
      email: email,
      studentId: 'STU${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      department: 'Computer Science',
      year: '3rd Year',
    );

    await StorageService.saveUser(user);
    _user = user;
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1000));

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _error = 'Please fill in all fields';
      _isLoading = false;
      notifyListeners();
      return false;
    }
    if (!email.contains('@')) {
      _error = 'Please enter a valid email';
      _isLoading = false;
      notifyListeners();
      return false;
    }
    if (password.length < 6) {
      _error = 'Password must be at least 6 characters';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    final user = UserModel(
      id: const Uuid().v4(),
      name: name,
      email: email,
      studentId: 'STU${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      department: 'Computer Science',
      year: '1st Year',
    );

    await StorageService.saveUser(user);
    _user = user;
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> updateProfile(UserModel updated) async {
    await StorageService.saveUser(updated);
    _user = updated;
    notifyListeners();
  }

  Future<void> logout() async {
    await StorageService.logout();
    _user = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
