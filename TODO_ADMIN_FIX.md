# Plan de Correction Section Admin

## Problèmes identifiés:

### 1. Bug critique dans admin_validations_screen.dart
- Lignes 443-444: Affiche l'objet TextEditingController au lieu du texte

### 2. Méthodes de rejet manquantes dans AdminService
- Pas de rejectAgent, rejectOwner, rejectProperty

### 3. Routes incohérentes
- Le dashboard pointe vers `/admin/properties` qui n'existe pas

### 4. Fonctionnalités manquantes
- Admin ne peut pas créer de propriété
- Rejet avec motif non implémenté

## Corrections à faire:

### Étape 1: Ajouter les méthodes de rejet dans AdminService
- [ ] rejectAgent(int agentId, String reason)
- [ ] rejectOwner(int ownerId, String reason)
- [ ] rejectProperty(int propertyId, String reason)

### Étape 2: Corriger admin_validations_screen.dart
- [ ] Corriger _rejectAgent pour utiliser .text du controller
- [ ] Corriger _rejectOwner pour utiliser .text du controller
- [ ] Corriger _rejectProperty pour utiliser .text du controller

### Étape 3: Corriger admin_agents_screen.dart
- [ ] Implémenter _rejectAgent avec motif

### Étape 4: Corriger admin_owners_screen.dart
- [ ] Implémenter _rejectOwner avec motif

### Étape 5: Corriger les routes dans main.dart
- [ ] Ajouter route /admin/properties -> AdminValidationsScreen
- [ ] ou corriger admin_dashboard_screen.dart

### Étape 6: Ajouter création de propriété pour Admin
- [ ] Ajouter bouton dans admin_all_properties_screen.dart
- [ ] Navigation vers CreatePropertyScreen

