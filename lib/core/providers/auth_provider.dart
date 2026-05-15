import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/notification_polling_service.dart';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  bool _isLoading = false;
  String? _errorMessage;
  String? _errorType;
  String? _hint;
  String? _suggestion;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get errorType => _errorType;
  String? get hint => _hint;
  String? get suggestion => _suggestion;
  bool get isAuthenticated => _user != null;

  // ================= INIT =================

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    // TODO: récupérer token si stocké localement

    _isLoading = false;
    notifyListeners();
  }

  // ================= LOGIN =================

  Future<bool> login(String email, String password, [String? matricule]) async {
    _isLoading = true;
    _errorMessage = null;
    _errorType = null;
    _hint = null;
    _suggestion = null;
    notifyListeners();

    try {
      final result = await _authService.login(email, password, matricule);

      if (result['success']) {
        _user = result['user'];

        // ✅ DÉMARRER POLLING APRÈS LOGIN
        NotificationPollingService().startPolling();

      } else {
        _errorMessage = result['message'];
        _errorType = result['error_type'];
        _hint = result['hint'];
        _suggestion = result['suggestion'];
      }

    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return _user != null;
  }

  // ================= REGISTER =================

  Future<bool> register(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _authService.register(data);
      return result['success'] ?? false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ================= PASSWORD =================

  Future<bool> forgotPassword(String email) async {
    final result = await _authService.forgotPassword(email);
    if (!result['success']) {
      _errorMessage = result['message'];
    }
    return result['success'];
  }

  Future<bool> resetPassword({
    required String email,
    required String token,
    required String password
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.resetPassword(
        email: email,
        token: token,
        password: password,
      );

      if (!result['success']) {
        _errorMessage = result['message'];
      }

      return result['success'];

    } catch (e) {
      _errorMessage = e.toString();
      return false;

    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ================= LOGOUT =================

  Future<void> logout() async {
    await _authService.logout();

    // ✅ STOP polling
    NotificationPollingService().stopPolling();

    _user = null;
    notifyListeners();
  }

  // ================= REFRESH =================

  void refreshUser() {
    notifyListeners();
  }
}