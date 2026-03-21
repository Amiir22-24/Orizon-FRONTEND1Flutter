// lib/core/providers/auth_provider.dart
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../utils/error_types.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final StorageService _storage = StorageService();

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
  
  /// Vérifie si l'erreur actuelle bloque la connexion
  bool get errorBlocksLogin {
    if (_errorType == null) return false;
    return AuthErrorTypes.blocksLogin(_errorType!);
  }
  
  /// Retourne le message d'erreur formaté avec hint et suggestion
  String get formattedErrorMessage {
    return ErrorHandler.formatErrorMessage(
      message: _errorMessage ?? 'Une erreur est survenue',
      hint: _hint,
      suggestion: _suggestion,
    );
  }

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await _storage.getUser();
      
      if (_user != null) {
        // Vérifier si le token est toujours valide
        final currentUser = await _authService.getCurrentUser();
        if (currentUser != null) {
          _user = currentUser;
        } else {
          _user = null;
        }
      }
    } catch (e) {
      _user = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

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
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _errorMessage = result['message'];
      _errorType = result['error_type'];
      _hint = result['hint'];
      _suggestion = result['suggestion'];
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    _errorType = null;
    _hint = null;
    _suggestion = null;
    notifyListeners();

    try {
      final result = await _authService.register(data);

      if (result['success']) {
        _user = result['user'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _errorMessage = result['message'];
      _errorType = result['error_type'];
      _hint = result['hint'];
      _suggestion = result['suggestion'];
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.logout();
      _user = null;
    } catch (e) {
      // Ignore errors
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshUser() async {
    try {
      final currentUser = await _authService.getCurrentUser();
      if (currentUser != null) {
        _user = currentUser;
        notifyListeners();
      }
    } catch (e) {
      // Ignore errors
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.forgotPassword(email);

      if (result['success']) {
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _errorMessage = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword({
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.resetPassword(
        token: token,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      if (result['success']) {
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _errorMessage = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        newPasswordConfirmation: newPasswordConfirmation,
      );

      if (result['success']) {
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _errorMessage = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> refreshToken() async {
    try {
      final result = await _authService.refreshToken();
      if (result['success']) {
        final token = result['token'];
        await _storage.saveToken(token);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}

