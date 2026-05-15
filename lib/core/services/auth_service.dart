import 'api_service.dart';
import '../models/user.dart';
import '../services/storage_service.dart';

// Constantes pour les types d'erreurs d'authentification
class AuthErrors {
  static const String emailNotFound = 'email_not_found';
  static const String invalidPassword = 'invalid_password';
  static const String validationPending = 'validation_pending';
  static const String validationRejected = 'validation_rejected';
  static const String accountInactive = 'account_inactive';
  static const String emailExists = 'email_exists';
  static const String phoneExists = 'phone_exists';
  static const String invalidEmail = 'invalid_email';
  static const String passwordMismatch = 'password_mismatch';
  static const String passwordTooShort = 'password_too_short';
  static const String invalidUserType = 'invalid_user_type';
  static const String ownerDetailsRequired = 'owner_details_required';
  
  static String getMessage(String errorType, {String? defaultMessage}) {
    final messages = {
      emailNotFound: 'Email non trouvé dans notre système',
      invalidPassword: 'Mot de passe incorrect',
      validationPending: 'Votre compte est en attente de validation',
      validationRejected: 'Votre demande de validation a été rejetée',
      accountInactive: 'Votre compte est inactif',
      emailExists: 'Cet email est déjà utilisé',
      phoneExists: 'Ce numéro de téléphone est déjà utilisé',
      invalidEmail: 'Format d\'email invalide',
      passwordMismatch: 'Les mots de passe ne correspondent pas',
      passwordTooShort: 'Le mot de passe doit contenir au moins 8 caractères',
    };
    return messages[errorType] ?? defaultMessage ?? 'Une erreur est survenue';
  }
}

class AuthService {
  final StorageService _storage = StorageService();

  // Login
  Future<Map<String, dynamic>> login(String email, String password, [String? matricule]) async {
    try {
      final data = {'email': email, 'password': password};
      if (matricule != null) data['matricule'] = matricule;
      final response = await ApiService.post('/auth/login', data: data);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          // Extraire et sauvegarder le token
          final token = data['data']['token']?.toString() ?? '';
          if (token.isNotEmpty) {
            await _storage.saveToken(token);
          }
          
          return {
            'success': true,
            'user': User.fromJson(data['data']['user']),
            'token': token,
          };
        }
        // Retourner error_type, hint et suggestion pour le traitement d'erreurs
        return {
          'success': false,
          'message': data['message'] ?? 'Erreur de connexion',
          'error_type': data['error_type'] ?? 'unknown',
          'hint': data['help'] ?? '',
          'suggestion': data['suggestion'] ?? '',
          'errors': data['errors'],
        };
      }

      return {'success': false, 'message': 'Erreur de connexion'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Register
  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    try {
      final response = await ApiService.post('/auth/register', data: data);

      if (response.statusCode == 201) {
        final responseData = response.data;
        if (responseData['success']) {
          // Extraire et sauvegarder le token
          final token = responseData['data']['token']?.toString() ?? '';
          if (token.isNotEmpty) {
            await _storage.saveToken(token);
          }
          
          return {
            'success': true,
            'user': User.fromJson(responseData['data']['user']),
            'token': token,
          };
        }
        return {
          'success': false,
          'message': responseData['message'] ?? 'Erreur d\'inscription',
          'error_type': responseData['error_type'] ?? 'unknown',
          'hint': responseData['help'] ?? '',
          'suggestion': responseData['suggestion'] ?? '',
          'errors': responseData['errors'],
        };
      }

      return {'success': false, 'message': 'Erreur d\'inscription'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Get current user
  Future<User?> getCurrentUser() async {
    try {
      final response = await ApiService.get('/auth/user');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return User.fromJson(data['data']);
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await ApiService.post('/auth/logout', data: {});
    } catch (e) {
      // Ignore errors
    }
  }

  // Forgot password - Send reset link
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await ApiService.post('/password/reset', data: {
        'email': email,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        return {
          'success': data['success'] ?? false,
          'message': data['message'] ?? 'Un email de réinitialisation a été envoyé',
        };
      }

      return {'success': false, 'message': response.data['message'] ?? 'Erreur'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Reset password with token
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String token,
    required String password,
  }) async {
    try {
      final response = await ApiService.post('/password/reset/confirm', data: {
        'email': email,
        'token': token,
        'password': password,
        'password_confirmation': password, // Assuming confirmation matches password for simplicity or backend expectation
      });

      if (response.statusCode == 200) {
        final data = response.data;
        return {
          'success': data['success'] ?? false,
          'message': data['message'] ?? 'Mot de passe réinitialisé avec succès',
        };
      }

      return {'success': false, 'message': response.data['message'] ?? 'Erreur'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Update profile
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await ApiService.put('/auth/profile', data: data);

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData['success']) {
          return {
            'success': true,
            'user': User.fromJson(responseData['data']),
          };
        }
        return {'success': false, 'message': responseData['message']};
      }

      return {'success': false, 'message': 'Erreur de mise à jour'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Change password
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    try {
      final response = await ApiService.post('/profile/password', data: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPasswordConfirmation,
      });

      if (response.statusCode == 200) {
        final responseData = response.data;
        return {
          'success': responseData['success'] ?? false,
          'message': responseData['message'],
        };
      }

      return {'success': false, 'message': 'Erreur de changement de mot de passe'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Refresh token
  Future<Map<String, dynamic>> refreshToken() async {
    try {
      final response = await ApiService.post('/auth/refresh', data: {});

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return {
            'success': true,
            'token': data['data']['token'],
          };
        }
      }

      return {'success': false, 'message': 'Erreur de rafraîchissement du token'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Upload profile photo
  Future<Map<String, dynamic>> uploadProfilePhoto(String filePath) async {
    try {
      final response = await ApiService.upload(
        '/auth/upload-photo',
        filePath,
        'photo',
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return {
            'success': true,
            'photoUrl': data['data']['photo_url'] ?? '',
          };
        }
        return {'success': false, 'message': data['message'] ?? 'Erreur upload'};
      }

      return {'success': false, 'message': 'Erreur lors de l\'upload'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Generate owner matricule (format: PROP-YYYY-XXXXXX)
  Future<String> generateOwnerMatricule() async {
    try {
      final year = DateTime.now().year;
      final response = await ApiService.get('/owners/next-matricule/$year');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return data['data']['matricule'] ?? 'PROP-$year-${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}';
        }
      }
      
      // Fallback: generate locally if API fails
      final sequence = DateTime.now().millisecondsSinceEpoch.toString().substring(9);
      return 'PROP-$year-$sequence';
    } catch (e) {
      // Fallback: generate locally if API fails
      final year = DateTime.now().year;
      final sequence = DateTime.now().millisecondsSinceEpoch.toString().substring(9);
      return 'PROP-$year-$sequence';
    }
  }
}
