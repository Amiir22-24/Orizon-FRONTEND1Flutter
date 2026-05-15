# Guide de Test d'Intégration - Admin Frontend Flutter

## 📋 Vue d'ensemble

Ce guide couvre les tests d'intégration pour vérifier que le frontend Admin Flutter fonctionne correctement avec le backend Laravel.

---

## 1. Configuration de l'Environnement

### Prérequis
```bash
# Backend (Laravel)
cd C:\xampp\htdocs\MyNewBackendOri
php artisan serve --port=8000

# Frontend (Flutter)
cd C:\mobile\flutter\Orizon-FRONTEND1Flutter
flutter run
```

### Vérifier connex

ivité
```bash
# Depuis le terminal Flutter
flutter doctor
flutter pub get
```

---

## 2. Tests du Dashboard Admin

### 2.1 Chargement du Dashboard
**Objectif**: Vérifier que tous les champs du dashboard s'affichent correctement

```dart
// Test dans admin_provider_test.dart
test('Dashboard loads all statistics', () async {
  final provider = AdminProvider();
  await provider.fetchDashboard();
  
  expect(provider.dashboard['total_users'], isNotNull);
  expect(provider.dashboard['total_properties'], isNotNull);
  expect(provider.dashboard['total_validated_properties'], isNotNull);
  expect(provider.dashboard['total_rejected_properties'], isNotNull);
  expect(provider.dashboard['total_agents'], isNotNull);
  expect(provider.dashboard['total_owners'], isNotNull);
});
```

### 2.2 Affichage des Métriques
**Test Manuel**:
1. Ouvrir l'Admin Dashboard
2. Vérifier que toutes les métriques s'affichent:
   - ✅ Utilisateurs (nombre total)
   - ✅ Propriétés (nombre total)
   - ✅ Propriétés Validées
   - ✅ Agents (nombre)
   - ✅ Propriétaires (nombre)
   - ✅ Propriétés Rejetées

---

## 3. Tests de Gestion des Utilisateurs

### 3.1 Création d'Agent
**Objectif**: Vérifier la création complète d'un agent

**Étapes**:
1. Naviguer vers Admin → Créer Agent
2. Remplir le formulaire:
   - Prénom: "Jean"
   - Nom: "Dupont"
   - Email: "jean.dupont@test.com"
   - Téléphone: "+221701234567"
   - Mot de passe: "Password123!"
3. Cliquer "Créer Agent"

**Résultats attendus**:
- ✅ Message de succès affiché
- ✅ Utilisateur apparaît dans la liste des agents
- ✅ Backend reçoit POST `/admin/users` avec `user_type: 'agent'`

**Code de test**:
```dart
test('Create agent successfully', () async {
  final adminProvider = AdminProvider();
  
  final result = await adminProvider.createAgent(
    firstName: 'Jean',
    lastName: 'Dupont',
    email: 'jean.dupont@test.com',
    phone: '+221701234567',
    password: 'Password123!',
  );
  
  expect(result['success'], true);
  expect(result['data']['user']['user_type'], 'agent');
});
```

### 3.2 Création de Propriétaire
**Procédure similaire** mais avec `user_type: 'owner'`

### 3.3 Listage des Utilisateurs
**Test Manuel**:
1. Aller à Admin → Utilisateurs
2. Vérifier les 3 onglets:
   - ✅ Onglet "Agents" - affiche les agents validés
   - ✅ Onglet "Propriétaires" - affiche les propriétaires validés
   - ✅ Onglet "Tous" - affiche tous les utilisateurs

---

## 4. Tests de Validation des Propriétés

### 4.1 Chargement des Propriétés en Attente
```dart
test('Load pending property validations', () async {
  final adminProvider = AdminProvider();
  
  final result = await adminProvider.fetchPendingValidations();
  
  expect(result['validations'], isNotNull);
  expect(result['stats']['total_pending'], isNotNull);
  expect(result['stats']['total_rejected'], isNotNull);
});
```

### 4.2 Validation d'une Propriété
**Test Manuel**:
1. Aller à Admin → Validation Propriétés
2. Cliquer sur "Valider" pour une propriété
3. Confirmer la validation

**Résultats attendus**:
- ✅ Requête PUT `/admin/properties/{id}/validate`
- ✅ Propriété disparaît de la liste "En Attente"
- ✅ Réapparaît dans "Validées"

```dart
test('Validate property with stars', () async {
  final adminProvider = AdminProvider();
  
  final result = await adminProvider.validateProperty(1, 5);
  
  expect(result['success'], true);
  expect(result['data']['star_rating'], 5);
});
```

### 4.3 Rejet d'une Propriété
**Test Manuel**:
1. Cliquer "Rejeter" sur une propriété
2. Entrer une raison: "Photos de mauvaise qualité"
3. Confirmer

**Vérifications**:
- ✅ POST `/admin/properties/{id}/reject` avec raison
- ✅ Propriété passe au statut "Rejeté"

---

## 5. Tests de Gestion des Retraits

### 5.1 Chargement des Retraits
```dart
test('Load withdrawals by status', () async {
  final adminProvider = AdminProvider();
  
  final pending = await adminProvider.fetchWithdrawals(status: 'pending');
  final approved = await adminProvider.fetchWithdrawals(status: 'approved');
  
  expect(pending, isNotEmpty);
  expect(approved, isNotEmpty);
});
```

### 5.2 Approbation d'un Retrait
**Test Manuel**:
1. Admin → Retraits → Onglet "En Attente"
2. Cliquer "Approuver"
3. Confirmer la boîte de dialogue

**Vérifications**:
- ✅ POST `/admin/withdrawals/{id}/approve`
- ✅ Retrait passe à "Approuvé"
- ✅ Fonds transférés à l'utilisateur

```dart
test('Approve withdrawal', () async {
  final adminProvider = AdminProvider();
  
  final result = await adminProvider.approveWithdrawal(1);
  
  expect(result['success'], true);
  expect(result['data']['status'], 'approved');
});
```

### 5.3 Rejet d'un Retrait
**Test Manuel**:
1. Cliquer "Rejeter"
2. Entrer raison: "Compte suspect"
3. Confirmer

---

## 6. Tests d'Erreurs et Cas Limites

### 6.1 Erreur 401 - Non autorisé
```dart
test('Handle 401 unauthorized error', () async {
  // Simuler token expiré
  final adminProvider = AdminProvider();
  
  // Token invalide
  expect(
    () => adminProvider.fetchDashboard(),
    throwsException,
  );
});
```

### 6.2 Erreur 422 - Validation échouée
**Scénario**: Email déjà utilisé lors création d'utilisateur

```dart
test('Handle 422 validation error', () async {
  final adminProvider = AdminProvider();
  
  try {
    await adminProvider.createAgent(
      firstName: 'Test',
      lastName: 'User',
      email: 'existing@email.com', // Email existant
      phone: '+221701234567',
      password: 'Password123!',
    );
    fail('Should have thrown exception');
  } catch (e) {
    expect(e.toString(), contains('422'));
  }
});
```

### 6.3 Données Manquantes
```dart
test('Handle null/missing data gracefully', () async {
  final adminProvider = AdminProvider();
  
  // Participer à fetchDashboard avec réponse vide
  final dashboard = adminProvider.dashboard;
  
  expect(dashboard['total_users'] ?? 0, isA<int>());
  expect(dashboard['total_properties'] ?? 0, isA<int>());
});
```

---

## 7. Tests de Pagination

### 7.1 Chargement avec Per Page
```dart
test('Load users with pagination', () async {
  final adminProvider = AdminProvider();
  
  final result1 = await adminProvider.fetchAllUsers(perPage: 10);
  final result2 = await adminProvider.fetchAllUsers(perPage: 20);
  
  expect(result1['users'].length, lessThanOrEqualTo(10));
  expect(result2['users'].length, lessThanOrEqualTo(20));
});
```

### 7.2 Navigation Entre Pages
**Test Manuel**:
1. Charger liste avec 10 par page
2. Vérifier bouton "Page Suivante"
3. Cliquer pour charger prochaine page

---

## 8. Tests de Recherche et Filtrage

### 8.1 Recherche d'Utilisateur
```dart
test('Search users by name', () async {
  final adminProvider = AdminProvider();
  
  await adminProvider.fetchAllUsers();
  
  final filtered = adminProvider.allUsers
    .where((u) => u.fullName.contains('Jean'))
    .toList();
  
  expect(filtered, isNotEmpty);
});
```

### 8.2 Filtrage par Statut
```dart
test('Filter users by status', () async {
  final adminProvider = AdminProvider();
  
  final result = await adminProvider.fetchAllUsers(status: 'validated');
  
  expect(result['users'], isNotEmpty);
});
```

---

## 9. Tests de Performance

### 9.1 Temps de Réponse Acceptable
```dart
test('Dashboard loads within 3 seconds', () async {
  final adminProvider = AdminProvider();
  
  final stopwatch = Stopwatch()..start();
  await adminProvider.fetchDashboard();
  stopwatch.stop();
  
  expect(
    stopwatch.elapsedMilliseconds,
    lessThan(3000),
  );
});
```

### 9.2 Pas de Fuites Mémoire
- Naviguer Admin → Dashboard → Utilisateurs → Propriétés → Retraits
- Répéter 10 fois
- Vérifier mémoire avec DevTools

---

## 10. Checklist de Test Complet

### Dashboard
- [ ] Toutes les métriques affichées
- [ ] Chiffres correspondent au backend
- [ ] Actualisation fonctionne

### Utilisateurs
- [ ] Création d'agent réussie
- [ ] Création de propriétaire réussie
- [ ] Liste correcte par type
- [ ] Recherche fonctionne
- [ ] Pagination fonctionne

### Propriétés
- [ ] Propriétés en attente affichées
- [ ] Validation réussie
- [ ] Rejet avec raison fonctionne
- [ ] Statut mis à jour immédiatement

### Retraits
- [ ] Liste par statut fonctionne
- [ ] Approbation réussie
- [ ] Rejet avec raison fonctionne
- [ ] Montants affichés correctement

### Erreurs
- [ ] Token expiré gérée
- [ ] Erreurs validation affichées
- [ ] Messages d'erreur clairs
- [ ] Pas de crash

---

## 11. Commandes Utiles

```bash
# Lancer tests
flutter test

# Lancer tests spécifiques
flutter test test/admin_provider_test.dart

# Afficher logs
flutter logs

# Profiler performance
flutter run --profile

# DevTools
flutter pub global run devtools
```

---

## 12. Endpoints à Tester

| Méthode | Endpoint | Test |
|---------|----------|------|
| GET | `/admin/dashboard/stats` | Dashboard |
| POST | `/admin/users` | Créer agent/propriétaire |
| GET | `/admin/users` | Lister utilisateurs |
| PUT | `/admin/users/{id}/status` | Mise à jour statut |
| GET | `/admin/pending-validations` | Propriétés en attente |
| PUT | `/admin/properties/{id}/validate` | Valider propriété |
| POST | `/admin/properties/{id}/reject` | Rejeter propriété |
| GET | `/admin/withdrawals` | Lister retraits |
| POST | `/admin/withdrawals/{id}/approve` | Approuver retrait |
| POST | `/admin/withdrawals/{id}/reject` | Rejeter retrait |

---

## 13. Dépannage

### "Token expiré"
```bash
# Reconnecter admin
1. Logout
2. Login avec admin@example.com
3. Réessayer
```

### "Propriété non trouvée (404)"
```bash
# Vérifier l'ID
GET http://localhost:8000/api/admin/properties
# Utiliser un ID existant
```

### "Erreur serveur (500)"
```bash
# Vérifier logs Laravel
cd C:\xampp\htdocs\MyNewBackendOri
tail -f storage/logs/laravel.log
```

---

## 14. Notes Importantes

✅ **Tous les endpoints utilisent Bearer Token**  
✅ **Format: Authorization: Bearer {token}**  
✅ **Réponse format: { "success": true/false, "data": {...}, "message": "..." }**  
✅ **Erreurs validation: 422 avec détails en `errors`**  
✅ **Non-autorisé: 401**  
✅ **Pagination: clé `data` contient le tableau**  

---

## 15. Validation Finale

Une fois tous les tests passés:

```
✅ Admin Dashboard fonctionne
✅ Gestion utilisateurs complète
✅ Validation propriétés automatique + manuelle
✅ Gestion retraits avec approbation
✅ Erreurs gérées proprement
✅ Performance acceptable
✅ UI responsive et intuitive
```

**Admin Frontend PRÊT POUR PRODUCTION** 🚀
