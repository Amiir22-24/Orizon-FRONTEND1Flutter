# ORIZON Mobile - Plan d'Implémentation Complet

## 📋 Résumé de l'Analyse

### ✅ Fonctionnalités PRÉSENTES (80%)

| Module | Status | Couverture |
|--------|--------|------------|
| Authentification | ✅ | Inscription, Connexion, Logout |
| Propriétés | ✅ | Liste, Vedettes, Recherche, Détail, Favoris |
| Notifications | ✅ | Liste, Non-lues, Marquer lu |
| Agent | ✅ | Dashboard, Propriétés, Commissions, Territoires |
| Owner | ✅ | Dashboard, Propriétés, Contrats, Retraits |
| Admin | ⚠️ Partiel | Dashboard, Validations, Utilisateurs |
| Contrats | ✅ | CRUD, Signature, Résiliation |
| Paiements | ✅ | CRUD, Mobile Money |
| Abonnements | ✅ | CRUD, Plans |

### ⚠️ Fonctionnalités MANQUANTES (20%)

| Module | Fonctionnalité | Priorité |
|--------|----------------|----------|
| **Auth** | Mot de passe oublié | Moyenne |
| **Auth** | Rafraîchir token | Moyenne |
| **Profil** | Upload photo profil | Moyenne |
| **Profil** | Changement mot de passe | Moyenne |
| **Propriétés** | Créer/Modifier bien (Agent/Owner) | **HAUTE** |
| **Admin** | Écrans de gestion admin complets | **HAUTE** |
| **Recherche** | Filtres avancés complets | Moyenne |
| **Inquiries** | Gestion complète des demandes | Moyenne |
| **Moving Services** | Services de déménagement | Basse |
| **Management** | Rapports de gestion | Moyenne |

---

## 🎯 PHASE 1: Authentification & Profil

### 1.1 Authentification Avancée

#### Fichiers à modifier:
- `lib/core/services/auth_service.dart`
- `lib/core/providers/auth_provider.dart`

#### Nouvelles méthodes:
```dart
// forgotPassword
Future<Map<String, dynamic>> forgotPassword(String email);

// resetPassword
Future<Map<String, dynamic>> resetPassword(String token, String password);

// refreshToken
Future<Map<String, dynamic>> refreshToken();
```

#### Écrans à créer:
- `lib/features/auth/screens/forgot_password_screen.dart`
- `lib/features/auth/screens/reset_password_screen.dart`

---

### 1.2 Gestion Profil Complète

#### Fichiers à modifier:
- `lib/features/profile/screens/profile_screen.dart`

#### Fonctionnalités:
- **Afficher profil**: GET /profile ✅ (existant)
- **Modifier profil**: PUT /profile ✅ (existant)
- **Photo profil**: POST /profile/photo ❌ MANQUANT
- **Mot de passe**: POST /profile/password ❌ MANQUANT

#### Modèle User à enrichir:
```dart
// Ajouter au modèle User
final String? ownerType;
final String? companyName;
final String? companyRegistration;
final String? validationStatus;
final String? idCardFront;
final String? idCardBack;
final double? commissionRate;
```

---

## 🏠 PHASE 2: Gestion des Propriétés

### 2.1 Créer/Modifier Propriété (Agent/Owner)

#### Fichiers à créer:
- `lib/features/property/screens/create_property_screen.dart`
- `lib/features/property/screens/edit_property_screen.dart`
- `lib/features/property/screens/property_form_screen.dart`

#### Formulaire complet:
```dart
// Données de base
- catalog_type (residential, commercial, project)
- property_type (appartement, maison, villa, etc.)
- operation_type (rent, sale, lease, reservation)
- title
- description
- price
- price_period (monthly, yearly, daily)
- condition

// Localisation
- address
- city
- region
- neighborhood
- latitude
- longitude

// Caractéristiques
- bedrooms
- bathrooms
- surface_area
- floors
- amenities (array)

// Scores (calculés automatiquement)
- comfort_score
- security_score
- accessibility_score
- management_score
- total_score
- star_rating

// Médias
- photos (upload multiple)

// Relations
- owner_id
- agent_id
```

#### Services à ajouter:
```dart
// property_service.dart
Future<Property> createProperty(Map<String, dynamic> data);
Future<Property> updateProperty(int id, Map<String, dynamic> data);
Future<bool> deleteProperty(int id);
```

---

### 2.2 Recherche Avancée

#### Fichier à modifier:
- `lib/features/search/screens/search_screen.dart`

#### Filtres à implémenter:
```dart
// Filtres existants (partiel)
- catalog_type
- property_type
- operation_type
- city
- min_price
- max_price
- star_rating

// Filtres manquants
- bedrooms (min, max)
- bathrooms (min, max)
- surface_area (min, max)
- amenities (array)
- condition
- region
- neighborhood
```

---

## 👑 PHASE 3: Administration Complète

### 3.1 Écrans Admin à créer

#### Liste des écrans:
```
lib/features/admin/
├── screens/
│   ├── admin_dashboard_screen.dart
│   ├── admin_properties_screen.dart
│   ├── admin_property_detail_screen.dart
│   ├── admin_users_screen.dart
│   ├── admin_user_detail_screen.dart
│   ├── admin_agents_screen.dart
│   ├── admin_owners_screen.dart
│   ├── admin_withdrawals_screen.dart
│   ├── admin_validations_screen.dart
│   └── admin_settings_screen.dart
└── widgets/
    ├── stats_card.dart
    ├── user_list_tile.dart
    ├── withdrawal_approve_dialog.dart
    └── validation_action_buttons.dart
```

#### Fonctionnalités par écran:

**Admin Dashboard:**
```dart
// Statistiques à afficher
- total_users
- total_properties
- total_contracts
- total_payments
- pending_validations
- pending_withdrawals
- recent_activities
```

**Admin Properties:**
```dart
// Actions
- Liste toutes propriétés (GET /admin/properties)
- Valider propriété avec étoiles (POST /admin/properties/{id}/validate)
- Mettre en avant (POST /admin/properties/{id}/feature)
- Modifier (PUT /admin/properties/{id})
- Supprimer (DELETE /admin/properties/{id})
```

**Admin Users:**
```dart
// Actions
- Liste utilisateurs (GET /admin/users)
- Modifier utilisateur (PUT /admin/users/{id})
- Suspendre (POST /admin/users/{id}/suspend)
- Activer (POST /admin/users/{id}/activate)
- Détail (GET /admin/users/{id})
```

**Admin Withdrawals:**
```dart
// Actions
- Liste retraits (GET /admin/withdrawals)
- Approuver (POST /admin/withdrawals/{id}/approve)
- Rejeter (POST /admin/withdrawals/{id}/reject)
```

---

## 📝 PHASE 4: Formulaires et Validation

### 4.1 Formulaires Backend à implémenter

| Formulaire | Endpoint | Status |
|------------|----------|--------|
| RegisterRequest | POST /auth/register | ✅ Existant |
| LoginRequest | POST /auth/login | ✅ Existant |
| UpdateProfileRequest | PUT /profile | ⚠️ Partiel |
| StorePropertyRequest | POST /properties | ❌ Manquant |
| UpdatePropertyRequest | PUT /properties/{id} | ❌ Manquant |
| StoreContractRequest | POST /contracts | ⚠️ Partiel |
| ProcessPaymentRequest | POST /payments | ✅ Existant |

### 4.2 Validation Rules

```dart
// StorePropertyRequest - Validation
validator: (value) {
  if (value.isEmpty) return 'Ce champ est requis';
  if (price <= 0) return 'Prix invalide';
  if (bedrooms < 0) return 'Nombre de chambres invalide';
  return null;
}

// RegisterRequest - Validation
validator: (value) {
  if (value.isEmpty) return 'Ce champ est requis';
  if (!EmailValidator.validate(value)) return 'Email invalide';
  if (value.length < 8) return 'Mot de passe trop court';
  return null;
}
```

---

## 🔔 PHASE 5: Notifications et Inquiries

### 5.1 Notifications Complètes

#### Fichiers existants:
- `lib/core/services/notification_service.dart` ✅
- `lib/core/providers/notification_provider.dart` ✅
- `lib/features/notifications/screens/notifications_screen.dart` ✅

#### Fonctionnalités manquantes:
```dart
// notification_service.dart
- deleteNotification(id) ✅ Existant
- markAsRead(id) ✅ Existant
- markAllAsRead() ✅ Existant
- fetchNotifications() ✅ Existant
- fetchUnreadNotifications() ✅ Existant

// À ajouter
Future<void> markAsRead(int id) // ✅
Future<void> markAllAsRead() // ✅
```

### 5.2 Inquiries (Demandes de Renseignements)

#### Service à créer:
```dart
// inquiry_service.dart
class InquiryService {
  Future<List<Inquiry>> getInquiries();
  Future<Inquiry> createInquiry(Map<String, dynamic> data);
  Future<Inquiry> getInquiryById(int id);
  Future<bool> updateInquiry(int id, Map<String, dynamic> data);
  Future<bool> deleteInquiry(int id);
}
```

#### Écran à créer:
- `lib/features/inquiries/screens/inquiries_screen.dart`

---

## 🚛 PHASE 6: Services de Déménagement

### 6.1 Service Complet

#### Service à créer:
```dart
// lib/core/services/moving_service.dart
class MovingService {
  Future<List<MovingService>> getServices();
  Future<MovingService> createService(Map<String, dynamic> data);
  Future<MovingService> getServiceById(int id);
  Future<bool> updateService(int id, Map<String, dynamic> data);
  Future<List<Map<String, dynamic>>> getQuotes();
}
```

#### Modèle à créer:
```dart
// lib/core/models/moving_service.dart
class MovingServiceModel {
  final int id;
  final String serviceType; // local, national, international
  final String departureAddress;
  final String arrivalAddress;
  final DateTime scheduledDate;
  final double estimatedVolume;
  final double estimatedWeight;
  final int itemCount;
  final bool packagingIncluded;
  final bool unpackingIncluded;
  final bool furnitureAssembly;
  final String? specialRequirements;
  final String status;
  final double? estimatedCost;
}
```

#### Écrans à créer:
- `lib/features/moving/screens/moving_services_screen.dart`
- `lib/features/moving/screens/moving_request_screen.dart`
- `lib/features/moving/screens/moving_quote_screen.dart`

---

## 📊 PHASE 7: Scoring et Notation

### 7.1 Calcul des Scores

#### Propriété existante (AgentService):
```dart
// calculatePropertyScore - ✅ Existant
Map<String, dynamic> calculatePropertyScore(Map<String, dynamic> propertyData) {
  int comfortScore = 0;      // Max 45 pts
  int securityScore = 0;     // Max 13 pts
  int accessibilityScore = 0; // Max 18 pts
  int managementScore = 0;    // Max 5 pts
  int totalScore = 0;
  
  // Attribution des étoiles
  int stars = 1;
  if (totalScore >= 100) stars = 5;
  else if (totalScore >= 75) stars = 4;
  else if (totalScore >= 50) stars = 3;
  else if (totalScore >= 30) stars = 2;
  
  return {
    'comfort_score': comfortScore,
    'security_score': securityScore,
    'accessibility_score': accessibilityScore,
    'management_score': managementScore,
    'total_score': totalScore,
    'stars': stars,
  };
}
```

### 7.2 Property Model à enrichir

```dart
// Ajouter au modèle Property
final int comfortScore;
final int securityScore;
final int accessibilityScore;
final int managementScore;
final int totalScore;
final PropertyFeatures? features;
```

#### Modèle à créer:
```dart
// lib/core/models/property_feature.dart
class PropertyFeature {
  // Construction
  final String wallType;      // béton_armé, parpaings, etc.
  final String roofType;      // tôle_ondulée, tuiles, etc.
  final String windowType;    // alu_pvc, baie_vitrée, etc.
  final String floorType;     // carrelage_luxe, parquet, etc.
  
  // Services
  final String waterSupply;   // tde, forage, chauffe_eau
  final String electricity;   // normes_internationales, groupe
  final String coolingSystem; // ac, ventilateur, centrale
  
  // Sécurité
  final String securityType;  // agent_caméra, gardien, concierge
  final String fenceType;     // électronique, brique, barbelés
  
  // Localisation
  final String locationType;  // résidentiel, urbain, populaire
  final String marketValue;   // très_élevée, élevée
  final bool floodRisk;
}
```

---

## 💰 PHASE 8: Paiements Mobile Money

### 8.1 Service existant (PaymentService) ✅

```dart
// Existant
Future<Payment> createPayment(Map<String, dynamic> data);
Future<Map<String, dynamic>> initiateMobileMoneyPayment({...});
Future<Map<String, dynamic>> verifyPayment(int paymentId);
Future<List<Payment>> getPayments();
```

### 8.2 Écrans de paiement à créer

- `lib/features/payment/screens/payment_screen.dart`
- `lib/features/payment/screens/payment_success_screen.dart`
- `lib/features/payment/screens/payment_history_screen.dart`

---

## 📅 PHASE 9: Abonnements (Subscriptions)

### 9.1 Service existant (SubscriptionService) ✅

```dart
// Existant
Future<List<Map<String, dynamic>>> getSubscriptions();
Future<Map<String, dynamic>> createSubscription(Map<String, dynamic> data);
Future<Map<String, dynamic>> renewSubscription(int subscriptionId);
Future<Map<String, dynamic>> cancelSubscription(int subscriptionId);
```

### 9.2 Écrans à créer

- `lib/features/subscription/screens/subscription_screen.dart`
- `lib/features/subscription/screens/subscription_plans_screen.dart`
- `lib/features/subscription/screens/subscription_detail_screen.dart`

---

## ✅ LISTE DE TÂCHES DÉTAILLÉE

### Tâches IMMÉDIATES (Haute Priorité)

- [ ] 1.1 Créer écran `create_property_screen.dart`
- [ ] 1.2 Créer écran `edit_property_screen.dart`
- [ ] 1.3 Implémenter upload de photos dans le formulaire
- [ ] 1.4 Créer écran `forgot_password_screen.dart`
- [ ] 1.5 Implémenter `auth_service.dart` forgotPassword
- [ ] 2.1 Créer écran `admin_dashboard_screen.dart`
- [ ] 2.2 Créer écran `admin_properties_screen.dart`
- [ ] 2.3 Créer écran `admin_users_screen.dart`
- [ ] 2.4 Créer écran `admin_withdrawals_screen.dart`

### Tâches COURANTES (Moyenne Priorité)

- [ ] 3.1 Enrichir modèle `Property` avec scores
- [ ] 3.2 Créer modèle `PropertyFeature`
- [ ] 3.3 Implémenter `property_service.dart` create/update
- [ ] 3.4 Créer écran `search_screen.dart` avancé
- [ ] 3.5 Créer modèle `Inquiry`
- [ ] 3.6 Créer service `InquiryService`
- [ ] 3.7 Créer écran `inquiries_screen.dart`

### Tâches DIFFÉRABLES (Basse Priorité)

- [ ] 4.1 Créer service `MovingService`
- [ ] 4.2 Créer modèle `MovingServiceModel`
- [ ] 4.3 Créer écrans `moving_services_screen.dart`
- [ ] 4.4 Enrichir modèle `User` avec champs agent/owner
- [ ] 4.5 Implémenter upload photo profil
- [ ] 4.6 Implémenter changement mot de passe

---

## 🔗 Dépendances entre Tâches

```
Phase 1: Auth & Profil
├── forgot_password_screen → auth_service.forgotPassword
├── reset_password_screen → auth_service.resetPassword
├── profile_screen (photo) → auth_service.uploadPhoto
└── profile_screen (password) → auth_service.changePassword

Phase 2: Propriétés
├── create_property_screen → property_service.createProperty
├── edit_property_screen → property_service.updateProperty
└── search_screen (avancé) → property_service.searchAdvanced

Phase 3: Admin
├── admin_dashboard → admin_service.getDashboard
├── admin_properties → admin_service.getAllProperties
├── admin_users → admin_service.getUsers
└── admin_withdrawals → admin_service.getWithdrawals
```

---

## 📁 Structure des Fichiers à Créer

```
lib/
├── core/
│   ├── models/
│   │   ├── property_feature.dart    [NOUVEAU]
│   │   ├── inquiry.dart              [NOUVEAU]
│   │   └── moving_service.dart       [NOUVEAU]
│   ├── services/
│   │   ├── inquiry_service.dart      [NOUVEAU]
│   │   ├── moving_service.dart       [NOUVEAU]
│   │   └── auth_service.dart         [MODIFIER]
│   └── providers/
│       └── inquiry_provider.dart     [NOUVEAU]
├── features/
│   ├── auth/
│   │   └── screens/
│   │       ├── forgot_password_screen.dart  [NOUVEAU]
│   │       └── reset_password_screen.dart   [NOUVEAU]
│   ├── property/
│   │   └── screens/
│   │       ├── create_property_screen.dart  [NOUVEAU]
│   │       ├── edit_property_screen.dart    [NOUVEAU]
│   │       └── property_form_screen.dart    [NOUVEAU]
│   ├── admin/
│   │   └── screens/
│   │       ├── admin_dashboard_screen.dart  [NOUVEAU]
│   │       ├── admin_properties_screen.dart [NOUVEAU]
│   │       ├── admin_users_screen.dart      [NOUVEAU]
│   │       ├── admin_withdrawals_screen.dart [NOUVEAU]
│   │       └── admin_validations_screen.dart [NOUVEAU]
│   ├── search/
│   │   └── screens/
│   │       └── search_screen.dart     [MODIFIER]
│   ├── inquiries/
│   │   ├── screens/
│   │   │   └── inquiries_screen.dart  [NOUVEAU]
│   │   └── widgets/
│   │       └── inquiry_tile.dart      [NOUVEAU]
│   ├── moving/
│   │   └── screens/
│   │       ├── moving_services_screen.dart  [NOUVEAU]
│   │       └── moving_request_screen.dart   [NOUVEAU]
│   └── profile/
│       └── screens/
│           └── profile_screen.dart    [MODIFIER]
```

---

## 🚀 Estimation du Temps

| Phase | Tâches | Temps Estimé |
|-------|--------|--------------|
| Phase 1 | Auth & Profil | 4-6 heures |
| Phase 2 | Propriétés | 6-8 heures |
| Phase 3 | Admin | 8-10 heures |
| Phase 4 | Formulaires | 2-4 heures |
| Phase 5 | Notifications | 2 heures |
| Phase 6 | Moving Services | 4-6 heures |
| Phase 7 | Scoring | 2-4 heures |
| Phase 8 | Paiements | 2-4 heures |
| Phase 9 | Abonnements | 2-4 heures |

**Total: ~32-46 heures de développement**

---

## 📌 Notes

1. Le backend fournit déjà tous les endpoints nécessaires
2. Les services API sont déjà créés pour la plupart
3. L'accent doit être mis sur les écrans UI et l'intégration
4. Le système de scoring est déjà implémenté dans AgentService
5. Les modèles de base sont déjà présents

