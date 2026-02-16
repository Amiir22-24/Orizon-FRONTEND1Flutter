# 📋 PLAN DE CORRECTIONS DE CONFORMITÉ BACKEND ORIZON

## 🎯 Objectif
Mettre en conformité le code Flutter avec l'architecture backend ORIZON v1.0

---

## 📊 RÉSUMÉ DES CORRECTIONS

| Priorité | Fichier | Type de correction | Temps estimé |
|----------|---------|-------------------|--------------|
| **HAUTE** | `auth_provider.dart` | Vérification validation_status | 30 min |
| **HAUTE** | `auth_service.dart` | Gestion error_type, help, suggestion | 45 min |
| **MOYENNE** | `property.dart` | Mapper condition & price_period | 20 min |
| **MOYENNE** | `user.dart` | Ajouter champ status | 10 min |
| **MOYENNE** | `notification.dart` | Ajouter actionRoute | 15 min |
| **FAIBLE** | `auth_service.dart` | Corriger endpoint /auth/user | 5 min |
| **FAIBLE** | `payment_service.dart` | Ajuster endpoints | 30 min |

---

## 🔧 PHASE 1: Authentication (HAUTE PRIORITÉ)

### 1.1 Modifier `lib/core/services/auth_service.dart`

**Objectifs:**
- Gérer `error_type`, `help`, `suggestion` dans les réponses d'erreur
- Ajouter des constantes pour les types d'erreurs
- Corriger l'endpoint `/auth/me` → `/auth/user`

```dart
// AJOUTER: Constantes d'erreurs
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
}

// DANS login(): Modifier pour retourner error_type
if (data['success'] == true) {
  // ... code existant ...
} else {
  return {
    'success': false,
    'message': data['message'] ?? 'Erreur de connexion',
    'error_type': data['error_type'] ?? 'unknown',
    'hint': data['help'] ?? '',
    'suggestion': data['suggestion'] ?? '',
    'errors': data['errors'],
  };
}

// DANS register(): Même modification que login()

// CORRIGER: getCurrentUser endpoint
// Changement: '/auth/me' → '/auth/user'
final response = await ApiService.get('/auth/user');
```

**Fichiers dépendants:** `auth_provider.dart`, `login_screen.dart`, `register_screen.dart`

---

### 1.2 Modifier `lib/core/providers/auth_provider.dart`

**Objectifs:**
- Ajouter la vérification du `validation_status` après login
- Stocker `error_type` pour affichage contextuel
- Ajouter méthode `isValidated()`, `isPending()`

```dart
// AJOUTER: Nouveaux champs
String? _errorType;
String? _hint;
String? _suggestion;

// GETTERS
String? get errorType => _errorType;
String? get hint => _hint;
String? get suggestion => _suggestion;

// MODIFIER: login() pour capturer error_type
final result = await _authService.login(email, password);
if (result['success']) {
  _user = result['user'];
  _errorType = null;
  _hint = null;
  _suggestion = null;
  // Vérifier validation_status
  if (!_user!.isAdmin && _user!.userType != 'user') {
    if (_user!.agentProfile?.validationStatus != 'validated' &&
        _user!.ownerProfile?.validationStatus != 'validated') {
      _errorType = 'validation_pending';
    }
  }
} else {
  _errorMessage = result['message'];
  _errorType = result['error_type'];
  _hint = result['hint'];
  _suggestion = result['suggestion'];
}

// AJOUTER: Méthodes de vérification
static bool isValidated(User user) {
  if (user.userType == 'user' || user.userType == 'admin') return true;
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

static String getValidationMessage(User user) {
  if (user.userType == 'agent') {
    final status = user.agentProfile?.validationStatus;
    if (status == 'pending') {
      return 'Votre compte agent est en attente de validation par l\'administrateur.';
    }
    if (status == 'rejected') {
      return 'Votre demande de validation a été rejetée.';
    }
  }
  if (user.userType == 'owner') {
    final status = user.ownerProfile?.validationStatus;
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

### 1.3 Modifier `lib/features/auth/screens/login_screen.dart`

**Objectifs:**
- Afficher `hint` et `suggestion` en cas d'erreur
- Gérer les erreurs de validation en attente

```dart
// DANS _handleLogin() après login échoué:
if (!success) {
  final errorType = authProvider.errorType;
  String message = authProvider.errorMessage ?? 'Erreur de connexion';
  
  // Ajouter le hint si disponible
  if (authProvider.hint != null && authProvider.hint!.isNotEmpty) {
    message += '\n\n💡 ${authProvider.hint}';
  }
  
  // Vérifier validation_pending
  if (errorType == 'validation_pending') {
    message = 'Votre compte est en attente de validation.\n'
        'Veuillez patienter pendant que l\'administrateur vérifie votre demande.';
  }
  
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: errorType == 'validation_pending' ? Colors.orange : Colors.red,
      action: errorType == 'validation_pending' 
        ? SnackBarAction(
            label: 'OK',
            onPressed: () {},
          )
        : null,
    ),
  );
}
```

---

## 🏠 PHASE 2: Propriétés (MOYENNE PRIORITÉ)

### 2.1 Modifier `lib/core/models/property.dart`

**Objectifs:**
- Ajouter les mappers pour `condition` et `price_period`
- Ajouter champ `status`

```dart
// AJOUTER: Classe de mapper
class PropertyMapper {
  // Mapper condition frontend → backend
  static String mapCondition(String frontendValue) {
    final mappings = {
      'renovation_needed': 'to_renovate',
      'old': 'to_renovate',
      'needs_work': 'to_renovate',
    };
    return mappings[frontendValue] ?? frontendValue;
  }
  
  // Mapper price_period frontend → backend
  static String mapPricePeriod(String frontendValue) {
    final mappings = {
      'yearly': 'annual',
    };
    return mappings[frontendValue] ?? frontendValue;
  }
}

// AJOUTER: Champ status manquant
final String status; // 'pending', 'approved', 'rejected', etc.

// DANS factory Property.fromJson():
status: json['status'] ?? 'pending',

// AJOUTER: Getter displayCondition
String get displayCondition {
  switch (condition) {
    case 'new': return 'Neuf';
    case 'good': return 'Bon état';
    case 'average': return 'État moyen';
    case 'to_renovate': return 'À rénover';
    default: return condition;
  }
}
```

---

### 2.2 Modifier `lib/core/services/property_service.dart`

**Objectifs:**
- Utiliser les mappers lors de la création
- Améliorer la gestion d'erreurs

```dart
// AJOUTER: Méthode helper pour mapper les données
Map<String, dynamic> _mapPropertyData(Map<String, dynamic> data) {
  final mapped = Map<String, dynamic>.from(data);
  
  // Mapper condition si présente
  if (mapped.containsKey('condition')) {
    mapped['condition'] = PropertyMapper.mapCondition(mapped['condition']);
  }
  
  // Mapper price_period si présent
  if (mapped.containsKey('price_period')) {
    mapped['price_period'] = PropertyMapper.mapPricePeriod(mapped['price_period']);
  }
  
  return mapped;
}

// MODIFIER: createProperty()
Future<Property> createProperty(Map<String, dynamic> data) async {
  try {
    final mappedData = _mapPropertyData(data);
    final response = await ApiService.post('/properties', data: mappedData);
    // ... reste du code ...
  }
}

// MODIFIER: updateProperty() avec le même mapper
```

---

## 👤 PHASE 3: Modèle User (FAIBLE PRIORITÉ)

### 3.1 Modifier `lib/core/models/user.dart`

**Objectifs:**
- Ajouter le champ `status`
- Ajouter helper `isValidated()`

```dart
// AJOUTER: Nouveau champ
final String status; // 'active', 'inactive', 'suspended'

// DANS constructor:
required this.status,

// DANS factory User.fromJson():
status: json['status'] ?? 'active',

// DANS toJson():
'status': status,

// MODIFIER: isAdmin, isAgent, isOwner getters
bool get isAdmin => userType == 'admin' || role == 'admin';
bool get isAgent => userType == 'agent' || role == 'agent';
bool get isOwner => userType == 'owner' || role == 'owner';
bool get isUser => userType == 'user' || (!isAgent && !isOwner && !isAdmin);

// AJOUTER: Méthode de validation
bool get isValidated {
  if (userType == 'user' || userType == 'admin') return true;
  if (userType == 'agent') {
    return agentProfile?.validationStatus == 'validated';
  }
  if (userType == 'owner') {
    return ownerProfile?.validationStatus == 'validated';
  }
  return false;
}

bool get isPendingValidation {
  if (userType == 'agent') {
    return agentProfile?.validationStatus == 'pending';
  }
  if (userType == 'owner') {
    return ownerProfile?.validationStatus == 'pending';
  }
  return false;
}
```

---

## 🔔 PHASE 4: Notifications (FAIBLE PRIORITÉ)

### 4.1 Modifier `lib/core/models/notification.dart`

**Objectifs:**
- Ajouter le getter `actionRoute`

```dart
// MODIFIER: Ajouter actionRoute getter
String? get actionRoute {
  switch (type) {
    case 'PropertyValidated':
      return '/properties/${data['property_id']}';
    case 'PropertyRejected':
      return '/properties/${data['property_id']}';
    case 'AgentValidated':
      return '/profile';
    case 'OwnerValidated':
      return '/profile';
    case 'NewInquiry':
      return '/inquiries/${data['inquiry_id']}';
    case 'NewViewing':
      return '/viewings/${data['viewing_id']}';
    case 'PaymentReceived':
      return '/payments/${data['payment_id']}';
    case 'AgentCommission':
      return '/agent/commissions';
    case 'WithdrawalProcessed':
      return '/owner/withdrawals';
    default:
      return '/notifications';
  }
}
```

---

## 💰 PHASE 5: Paiements (MOYENNE PRIORITÉ)

### 5.1 Modifier `lib/core/services/payment_service.dart`

**Objectifs:**
- Ajuster les endpoints selon le guide
- Améliorer la gestion de la réponse

```dart
// CORRIGER: initiateMobileMoneyPayment - ajouter operator
Future<Map<String, dynamic>> initiateMobileMoneyPayment({
  required double amount,
  required String phoneNumber,
  required String operator, // 'toogocel' | 'moov'
  required String paymentType, // 'rent' | 'deposit' | 'commission' | 'subscription'
  int? propertyId,
  int? contractId,
}) async {
  try {
    final response = await ApiService.post('/payments/mobile-money/initiate', data: {
      'amount': amount,
      'phone': phoneNumber,
      'operator': operator,
      'payment_type': paymentType,
      if (propertyId != null) 'property_id': propertyId,
      if (contractId != null) 'contract_id': contractId,
    });
    
    if (response.statusCode == 200) {
      final data = response.data;
      if (data['success']) {
        return {
          'success': true,
          'transaction_id': data['data']['transaction_id'],
          'status': data['data']['status'],
          'checkout_url': data['data']['checkout_url'],
          'message': data['message'],
        };
      }
      return {'success': false, 'message': data['message']};
    }
    
    return {'success': false, 'message': 'Erreur lors de l\'initiation'};
  } catch (e) {
    return {'success': false, 'message': e.toString()};
  }
}

// CORRIGER: verifyPayment - utiliser transaction_id
Future<Map<String, dynamic>> verifyPayment(String transactionId) async {
  try {
    final response = await ApiService.post(
      '/payments/mobile-money/verify',
      data: {'transaction_id': transactionId},
    );
    
    if (response.statusCode == 200) {
      final data = response.data;
      return {
        'success': data['success'] ?? false,
        'status': data['data']['status'] ?? 'failed',
        'message': data['message'],
      };
    }
    
    return {'success': false, 'status': 'failed'};
  } catch (e) {
    return {'success': false, 'status': 'error', 'message': e.toString()};
  }
}
```

---

## 📁 FICHIERS À CRÉER

### 6.1 Créer `lib/core/utils/error_types.dart`

```dart
class ErrorTypes {
  // Authentication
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
  
  // Property
  static const String propertyNotFound = 'property_not_found';
  static const String propertyValidationFailed = 'property_validation_failed';
  static const String photosLimitExceeded = 'photos_limit_exceeded';
  static const String photoSizeExceeded = 'photo_size_exceeded';
  
  // Generic
  static const String unknown = 'unknown';
  static const String validationError = 'validation_error';
  static const String unauthorized = 'unauthorized';
  static const String serverError = 'server_error';
  
  // Helper pour les messages
  static String getMessage(String errorType, {String? defaultMessage}) {
    final messages = {
      emailNotFound: 'Email non trouvé',
      invalidPassword: 'Mot de passe incorrect',
      validationPending: 'En attente de validation',
      validationRejected: 'Validation rejetée',
      accountInactive: 'Compte inactif',
      emailExists: 'Cet email est déjà utilisé',
      phoneExists: 'Ce numéro de téléphone est déjà utilisé',
      invalidEmail: 'Email invalide',
      passwordMismatch: 'Les mots de passe ne correspondent pas',
      passwordTooShort: 'Le mot de passe est trop court',
    };
    return messages[errorType] ?? defaultMessage ?? 'Une erreur est survenue';
  }
}
```

---

## 📝 LISTE DE VÉRIFICATION POST-CORRECTION

### Authentification
- [ ] La gestion des tokens Sanctum fonctionne
- [ ] Les réponses `success: false` sont gérées correctement
- [ ] `error_type` est utilisé pour le traitement des erreurs
- [ ] Les messages `help` et `suggestion` s'affichent
- [ ] `validation_status` est vérifié pour agents/propriétaires
- [ ] Le refresh token automatique fonctionne

### Propriétés
- [ ] Le mapper pour `condition` fonctionne (`renovation_needed` → `to_renovate`)
- [ ] Le mapper pour `price_period` fonctionne (`yearly` → `annual`)
- [ ] L'upload de photos fonctionne (max 20, 5MB)
- [ ] Les formats de photos acceptés: jpeg, png, jpg, gif

### Notifications
- [ ] Le service de récupération des notifications fonctionne
- [ ] Le badge de notifications non lues s'affiche
- [ ] Les actions selon le type de notification fonctionnent

### Paiements
- [ ] Le flux Mobile Money (Togocel, Moov) fonctionne
- [ ] La vérification du statut de paiement fonctionne

---

## 🚀 ORDRE D'EXÉCUTION RECOMMANDÉ

1. **Phase 1.1** - auth_service.dart (45 min)
2. **Phase 1.2** - auth_provider.dart (30 min)
3. **Phase 1.3** - login_screen.dart (15 min)
4. **Phase 2.1** - property.dart (20 min)
5. **Phase 2.2** - property_service.dart (20 min)
6. **Phase 3.1** - user.dart (10 min)
7. **Phase 4.1** - notification.dart (15 min)
8. **Phase 5.1** - payment_service.dart (30 min)
9. **Phase 6.1** - error_types.dart (10 min)

**Temps total estimé:** ~3 heures

---

*Document généré le: ${DATE}*
*Projet: ORIZON Mobile - Flutter*

