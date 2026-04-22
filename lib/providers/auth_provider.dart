import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/task.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _errorMessage;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get errorMessage => _errorMessage;

  // ─── CEK STATUS LOGIN SAAT APP DIBUKA ────────────────
  Future<void> checkLoginStatus() async {
    _isLoading = true;
    notifyListeners();

    final loggedIn = await _authService.isLoggedIn();
    if (loggedIn) {
      _user = await _authService.getMe();
      _isLoggedIn = _user != null;
    }

    _isLoading = false;
    notifyListeners();
  }

  // ─── LOGIN ───────────────────────────────────────────
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.login(username, password);

    if (result['success'] == true) {
      _user = result['user'];
      _isLoggedIn = true;
    } else {
      _errorMessage = result['message'];
    }

    _isLoading = false;
    notifyListeners();
    return result['success'] == true;
  }

  // ─── REGISTER ────────────────────────────────────────
  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String fullName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.register(
      username: username,
      email: email,
      password: password,
      fullName: fullName,
    );

    _isLoading = false;
    notifyListeners();
    return result;
  }

  // ─── LOGOUT ──────────────────────────────────────────
  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _isLoggedIn = false;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
