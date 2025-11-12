import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  bool get isOwner => _user?.role == UserRole.owner || _user?.role == UserRole.admin;

  AuthProvider() {
    _user = _authService.currentUser;
  }

  Future<bool> registerWithEmail({
    required String email,
    required String password,
    required String name,
    required String phoneNumber,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await _authService.registerWithEmail(
        email: email,
        password: password,
        name: name,
        phoneNumber: phoneNumber,
      );
      _isLoading = false;
      notifyListeners();
      return _user != null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> registerWithPhone({
    required String phoneNumber,
    required String name,
    String? email,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await _authService.registerWithPhone(
        phoneNumber: phoneNumber,
        name: name,
        email: email,
      );
      _isLoading = false;
      notifyListeners();
      return _user != null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginWithEmail({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await _authService.loginWithEmail(
        email: email,
        password: password,
      );
      _isLoading = false;
      notifyListeners();
      return _user != null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginWithPhone({
    required String phoneNumber,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await _authService.loginWithPhone(phoneNumber: phoneNumber);
      _isLoading = false;
      notifyListeners();
      return _user != null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginAsOwner({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await _authService.loginAsOwner(
        email: email,
        password: password,
      );
      _isLoading = false;
      notifyListeners();
      return _user != null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }
}


