# 📋 PLAN D'IMPLÉMENTATION CONFORMITÉ BACKEND ORIZON

## 🎯 Objectif
Mettre le code Flutter en conformité avec l'architecture backend Laravel documentée.

---

## 🔴 PHASE 1: CORRECTIONS CRITIQUES (Priorité Haute)

### 1.1 Corriger PaymentService - Mobile Money
**Fichier:** `lib/core/services/payment_service.dart`

```dart
// AVANT
Future<Map<String, dynamic>> initiateMobileMoneyPayment({
  required int paymentId,
  required String phone,
}) async {
  final response = await ApiService.post('/payments/mobile-money/initiate', data: {
    'payment_id': paymentId,
    'phone': phone,
  });
}

// APRÈS
Future<Map<String, dynamic>> initiateMobileMoneyPayment({
  required double amount,
  required String phoneNumber,
  required String operator, // 'toogocel' | 'moov'
  required String paymentType, // 'rent' | 'deposit' | 'commission' | 'subscription'
  int? propertyId,
  int? contractId,
}) async {
  final response = await ApiService.post('/payments/mobile-money/initiate', data: {
    'amount': amount,
    'phone_number': phoneNumber,
    'operator': operator,
    'payment_type': paymentType,
    if (propertyId != null) 'property_id': propertyId,
    if (contractId != null) 'contract_id': contractId,
  });
}

// CORRIGER verifyPayment
// AVANT
Future<Map<String, dynamic>> verifyPayment(int paymentId) async {
  final response = await ApiService.post('/payments/mobile-money/verify', data: {
    'payment_id': paymentId,
  });
}

// APRÈS
Future<Map<String, dynamic>> verifyPayment(String transactionId) async {
  final response = await ApiService.post('/payments/mobile-money/verify', data: {
    'transaction_id': transactionId,
  });
}
```

### 1.3 Ajouter champ status dans User model
**Fichier:** `lib/core/models/user.dart`

```dart
// Ajouter ce champ
final String? status; // 'active', 'inactive', 'suspended'

// Dans constructor
User({
  // ... champs existants
  this.status,
});

// Dans factory
factory User.fromJson(Map<String, dynamic> json) {
  return User(
    // ... champs existants
    status: json['status'],
  );
}

// Ajouter méthodes de validation
bool isValidated() {
  if (userType == 'user' || userType == 'admin') return true;
  if (userType == 'agent') {
    return agentProfile?.validationStatus == 'validated';
  }
  if (userType == 'owner') {
    return ownerProfile?.validationStatus == 'validated';
  }
  return false;
}

bool isPendingValidation() {
  if (userType == 'agent') {
    return agentProfile?.validationStatus == 'pending';
  }
  if (userType == 'owner') {
    return ownerProfile?.validationStatus == 'pending';
  }
  return false;
}

String getValidationMessage() {
  if (userType == 'agent') {
    final status = agentProfile?.validationStatus;
    if (status == 'pending') {
      return 'Votre compte agent est en attente de validation par l\'administrateur.';
    }
    if (status == 'rejected') {
      return 'Votre demande de validation a été rejetée.';
    }
  }
  if (userType == 'owner') {
    final status = ownerProfile?.validationStatus;
    if (status == 'pending') {
      return 'Votre compte propriétaire est en attente de validation.';
    }
    if (status == 'rejected') {
      return 'Votre demande de validation a été rejetée.';
    }
  }
  return '';
}
```

---

## 🟡 PHASE 2: AMÉLIORATIONS IMPORTANTES (Priorité Moyenne)

### 2.1 Créer PropertyMapper
**Fichier:** `lib/core/utils/property_mapper.dart` (créer dossier utils)

```dart
class PropertyMapper {
  // Mapper la condition du frontend vers le backend
  static String mapCondition(String frontendValue) {
    final mappings = {
      'renovation_needed': 'to_renovate',
      'old': 'to_renovate',
      'needs_work': 'to_renovate',
    };
    return mappings[frontendValue] ?? frontendValue;
  }
  
  // Mapper price_period
  static String mapPricePeriod(String frontendValue) {
    final mappings = {
      'yearly': 'annual',
    };
    return mappings[frontendValue] ?? frontendValue;
  }
  
  // Mapper les équipements
  static List<String> mapAmenities(List<String> amenities) {
    return amenities.map((e) => e.trim()).toList();
  }
  
  // Mapper catalog type
  static String mapCatalogType(String frontendValue) {
    return frontendValue; // Add mappings if needed
  }
}
```

### 2.2 Ajouter actionRoute dans NotificationModel
**Fichier:** `lib/core/models/notification.dart`

```dart
// Ajouter getter
String? get actionRoute {
  return switch (type) {
    'PropertyValidated' => data['property_id'] != null 
        ? '/properties/${data['property_id']}' 
        : null,
    'PropertyRejected' => data['property_id'] != null 
        ? '/properties/${data['property_id']}' 
        : null,
    'AgentValidated' => '/profile',
    'OwnerValidated' => '/profile',
    'NewInquiry' => data['inquiry_id'] != null 
        ? '/inquiries/${data['inquiry_id']}' 
        : null,
    'NewViewing' => data['viewing_id'] != null 
        ? '/viewings/${data['viewing_id']}' 
        : null,
    'PaymentReceived' => '/payments',
    'AgentCommission' => '/agent/commissions',
    'SubscriptionExpiring' => '/subscription',
    'WithdrawalProcessed' => '/owner/withdrawals',
    _ => '/notifications',
  };
}
```

### 2.3 Créer error_types.dart centralisé
**Fichier:** `lib/core/utils/error_types.dart`

```dart
// Types d'erreurs d'authentification
class AuthErrorTypes {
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

// Types d'erreurs de propriété
class PropertyErrorTypes {
  static const String titleRequired = 'title_required';
  static const String priceRequired = 'price_required';
  static const String addressRequired = 'address_required';
  static const String cityRequired = 'city_required';
  static const String invalidPrice = 'invalid_price';
  static const String tooManyPhotos = 'too_many_photos';
  static const String photoTooLarge = 'photo_too_large';
  static const String invalidPhotoFormat = 'invalid_photo_format';
}
```

---

## 🟢 PHASE 3: AMÉLIORATIONS ÉCRANS (Priorité Basse)

### 3.1 Améliorer LoginScreen - Afficher hint/suggestion
**Fichier:** `lib/features/auth/screens/login_screen.dart`

```dart
// Dans _handleLogin(), après login échoué:
if (!success) {
  final errorType = authProvider.errorType; // Nécessite ajout dans provider
  final hint = authProvider.hint; // Nécessite ajout dans provider
  final suggestion = authProvider.suggestion; // Nécessite ajout dans provider
  
  // Afficher message principal
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(authProvider.errorMessage ?? 'Erreur de connexion'),
          if (hint.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(hint, style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
          ],
          if (suggestion.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(suggestion, style: TextStyle(fontSize: 12, color: Colors.amber)),
          ],
        ],
      ),
      backgroundColor: Colors.red,
    ),
  );
  
  // Gérer validation_pending spécifiquement
  if (errorType == 'validation_pending') {
    // Afficher un dialog avec plus d'informations
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('En attente de validation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.pending, size: 48, color: Colors.orange),
            const SizedBox(height: 16),
            Text(authProvider.errorMessage ?? 'Votre compte est en attente de validation.'),
            const SizedBox(height: 8),
            const Text(
              'L\'administrateur doit valider votre compte avant de pouvoir vous connecter.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
```

### 3.2 Améliorer AuthProvider - Ajouter errorType, hint, suggestion
**Fichier:** `lib/core/providers/auth_provider.dart`

```dart
class AuthProvider with ChangeNotifier {
  // ... existantes
  String? _errorType;
  String? _hint;
  String? _suggestion;
  
  String? get errorType => _errorType;
  String? get hint => _hint;
  String? get suggestion => _suggestion;
  
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    _errorType = null;
    _hint = null;
    _suggestion = null;
    notifyListeners();

    try {
      final result = await _authService.login(email, password);

      if (result['success']) {
        _user = result['user'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _errorMessage = result['message'];
      _errorType = result['error_type']; // Ajouter
      _hint = result['hint']; // Ajouter
      _suggestion = result['suggestion']; // Ajouter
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
  
  void clearError() {
    _errorMessage = null;
    _errorType = null;
    _hint = null;
    _suggestion = null;
    notifyListeners();
  }
}
```

### 3.3 Créer UserValidationService
**Fichier:** `lib/core/services/user_validation_service.dart`

```dart
import '../models/user.dart';

class UserValidationService {
  static bool isValidated(User user) {
    if (user.userType == 'user' || user.userType == 'admin') {
      return true;
    }
    
    if (user.userType == 'agent') {
      return user.agentProfile?.validationStatus == 'validated';
    }
    
    if (user.userType == 'owner') {
      return user.ownerProfile?.validationStatus == 'validated';
    }
    
    return false;
  }
  
  static bool isPending(User user) {
    if (user.userType == 'agent') {
      return user.agentProfile?.validationStatus == 'pending';
    }
    if (user.userType == 'owner') {
      return user.ownerProfile?.validationStatus == 'pending';
    }
    return false;
  }
  
  static bool isRejected(User user) {
    if (user.userType == 'agent') {
      return user.agentProfile?.validationStatus == 'rejected';
    }
    if (user.userType == 'owner') {
      return user.ownerProfile?.validationStatus == 'rejected';
    }
    return false;
  }
  
  static String getValidationMessage(User user) {
    if (user.userType == 'agent') {
      final status = user.agentProfile?.validationStatus;
      if (status == 'pending') {
        return 'Votre compte agent est en attente de validation par l\'administrateur.';
      }
      if (status == 'rejected') {
        return 'Votre demande de validation a été rejetée. Veuillez contacter l\'administrateur.';
      }
    }
    if (user.userType == 'owner') {
      final status = user.ownerProfile?.validationStatus;
      if (status == 'pending') {
        return 'Votre compte propriétaire est en attente de validation par l\'administrateur.';
      }
      if (status == 'rejected') {
        return 'Votre demande de validation a été rejetée. Veuillez contacter l\'administrateur.';
      }
    }
    return '';
  }
  
  static bool canCreateProperty(User user) {
    if (user.userType == 'user') return false;
    if (user.userType == 'admin') return true;
    return isValidated(user);
  }
  
  static bool canViewCommissions(User user) {
    return user.userType == 'agent' && isValidated(user);
  }
}
```

---

## 📋 RÉSUMÉ DES FICHIERS À MODIFIER

| Fichier | Modification | Priorité |
|---------|--------------|----------|
| `lib/core/services/api_service.dart` | Corriger baseUrl | 🔴 Haute |
| `lib/core/services/payment_service.dart` | Corriger paramètres Mobile Money | 🔴 Haute |
| `lib/core/models/user.dart` | Ajouter status + méthodes validation | 🔴 Haute |
| `lib/core/utils/property_mapper.dart` | Créer mapper propriétés | 🟡 Moyenne |
| `lib/core/models/notification.dart` | Ajouter actionRoute | 🟡 Moyenne |
| `lib/core/utils/error_types.dart` | Créer fichier centralisé | 🟡 Moyenne |
| `lib/core/services/user_validation_service.dart` | Créer service validation | 🟡 Moyenne |
| `lib/core/providers/auth_provider.dart` | Ajouter errorType, hint, suggestion | 🟢 Basse |
| `lib/features/auth/screens/login_screen.dart` | Afficher hint/suggestion | 🟢 Basse |

---

## 🚀 ORDRE D'EXÉCUTION RECOMMANDÉ

1. **Jour 1:** Phase 1 (Corrections critiques)
2. **Jour 2:** Phase 2 (Améliorations importantes)
3. **Jour 3:** Phase 3 (Améliorations écrans) + Tests

---

*Document généré le: 2025*
*Projet: ORIZON - Backend Laravel & Frontend Flutter*

