# 📋 PLAN D'IMPLÉMENTATION CONFORMITÉ ORIZON

## 🎯 Objectif
Implémenter les corrections pour mettre l'application en conformité avec le backend Laravel.

---

## 🔴 PHASE 1: CORRECTIONS CRITIQUES (Priorité Haute)

### 1.1 Corriger PaymentService - Mobile Money
- [ ] Mettre à jour `initiateMobileMoneyPayment` avec les bons paramètres
- [ ] Corriger `verifyPayment` pour utiliser `transaction_id`
- [ ] **Fichier:** `lib/core/services/payment_service.dart`

### 1.2 Ajouter champ status dans User model ✅ FAIT
- [x] Ajouter `status` field dans `User` model
- [x] Ajouter méthodes `isValidated()`, `isPendingValidation()`
- [x] Ajouter méthode `getValidationMessage()`
- [x] Ajouter méthodes `canCreateProperty`, `canViewCommissions`
- [x] **Fichier:** `lib/core/models/user.dart`

### 1.3 Corriger ApiService baseUrl
- [ ] Changer `localhost` pour `10.0.2.2` (Android Emulator)
- [ ] **Fichier:** `lib/core/services/api_service.dart`

---

## 🟡 PHASE 2: AMÉLIORATIONS IMPORTANTES (Priorité Moyenne)

### 2.1 Créer PropertyMapper ✅ FAIT
- [x] Créer mapper pour les valeurs frontend → backend
- [x] Mapper condition, price_period, amenities
- [x] Mapper property_type (Français → Anglais)
- [x] **Fichier:** `lib/core/utils/property_mapper.dart` (créé)

### 2.2 Ajouter actionRoute dans NotificationModel ✅ FAIT
- [x] Ajouter getter `actionRoute` selon le type de notification
- [x] Ajouter getter `icon` pour l'icône selon le type
- [x] **Fichier:** `lib/core/models/notification.dart`

### 2.3 Créer error_types.dart centralisé ✅ FAIT
- [x] Créer classes avec tous les types d'erreurs (Auth, Property, Payment, Validation, Common)
- [x] Messages associés pour chaque type
- [x] Classe ErrorHandler utilitaire
- [x] **Fichier:** `lib/core/utils/error_types.dart` (créé)

### 2.4 Créer UserValidationService
- [ ] Méthodes: isValidated, isPending, isRejected
- [ ] Messages de validation selon le type d'utilisateur
- [ ] **Fichier:** `lib/core/services/user_validation_service.dart` (créer)

---

## 🟢 PHASE 3: AMÉLIORATIONS ÉCRANS (Priorité Basse)

### 3.1 Améliorer LoginScreen ✅ FAIT
- [x] Afficher hint et suggestion de l'API
- [x] Gérer spécifiquement `validation_pending` avec AlertDialog
- [x] SnackBar avec hint et suggestion pour autres erreurs
- [ ] **Fichier:** `lib/features/auth/screens/login_screen.dart`

### 3.2 Améliorer AuthProvider ✅ FAIT
- [x] Ajouter `_errorType`, `_hint`, `_suggestion`
- [x] Ajouter `errorBlocksLogin`, `formattedErrorMessage`
- [x] Méthode `clearError()` mise à jour
- [ ] **Fichier:** `lib/core/providers/auth_provider.dart`

### 3.3 Améliorer RegisterScreen
- [ ] Afficher hint/suggestion en cas d'erreur
- [ ] Gérer `email_exists`, `phone_exists`
- [ ] **Fichier:** `lib/features/auth/screens/register_screen.dart`

---

## 📋 PHASE 4: CONFORMITÉ BACKEND (Coordination)

### 4.1 Endpoint pour matricule owner
- [ ] Vérifier que `/agent/owners/by-matricule/{matricule}` fonctionne
- [ ] Tester la vérification dans `create_property_with_owner_screen.dart`

### 4.2 Endpoint pending-validations admin
- [ ] Vérifier format de réponse
- [ ] Tester l'affichage dans `admin_validations_screen.dart`

### 4.3 Endpoint propriétés validées
- [ ] Vérifier que `/properties/validated` retourne les bonnes données
- [ ] Tester l'affichage des propriétés

---

## 📝 NOTES

### Format des dates
- Backend: ISO 8601 (`2025-01-15T10:30:00Z`)
- Flutter: `DateTime.parse()`

### Format des nombres
- Prix: `double` (ex: 150000.00)
- Commission rate: `double` (ex: 75.00)

### Format des booléens
- API: `true`/`false` (JSON booléen)
- Ne pas utiliser `"true"`/`"false"` (string)

### Types d'erreurs courants
- `validation_pending` → Afficher message "en attente de validation"
- `validation_rejected` → Afficher message "demande rejetée"
- `email_not_found` → "Email non trouvé"
- `invalid_password` → "Mot de passe incorrect"

---

## 🚀 ORDRE D'EXÉCUTION RECOMMANDÉ

1. **Jour 1:** Phase 1 (Corrections critiques - PaymentService, User, ApiService)
2. **Jour 2:** Phase 2 (Améliorations importantes - Mapper, Notifications, Errors)
3. **Jour 3:** Phase 3 (Améliorations écrans - Login, Register)
4. **Jour 4:** Phase 4 (Coordination backend - Tests)

---

*Document créé le: 2025*
*Projet: ORIZON - Application Immobilière Flutter*

