# Plan de Correction Admin Dashboard

## Tâches à effectuer:

### 1. Mettre à jour le modèle User
- [ ] Ajouter `validation_notes` (String?)
- [ ] Ajouter `validated_at` (DateTime?)

### 2. Ajouter les méthodes dans AdminService
- [ ] `getAllUsers({String? status, String? type})` - récupérer tous les utilisateurs
- [ ] `getAllAgents()` - récupérer tous les agents
- [ ] `getAllOwners()` - récupérer tous les propriétaires

### 3. Ajouter les méthodes dans AdminProvider
- [ ] `List<User> _allUsers = []`
- [ ] `List<User> _allAgents = []`
- [ ] `List<User> _allOwners = []`
- [ ] `fetchAllUsers()` - getter
- [ ] `fetchAllAgents()` - getter
- [ ] `fetchAllOwners()` - getter
- [ ] `updateUserStatus(int userId, String status)` - mettre à jour le statut

### 4. Créer AdminUsersScreen (nouveau fichier)
- [ ] Créer l'écran avec onglets (Tous/Agents/Propriétaires)
- [ ] Afficher la liste des utilisateurs avec leur statut
- [ ] Boutons pour valider/rejeter directement depuis la liste

### 5. Corriger la route dans main.dart
- [ ] Changer `/admin/users` pour pointer vers `AdminUsersScreen`

### 6. Implémenter _rejectProperty dans AdminPropertiesScreen
- [ ] Ajouter le dialogue de rejet avec motif
- [ ] Appeler `adminProvider.rejectProperty()`

## Avancement:
- [ ] Tâche 1: Mise à jour User model
- [ ] Tâche 2: AdminService methods
- [ ] Tâche 3: AdminProvider methods
- [ ] Tâche 4: AdminUsersScreen
- [ ] Tâche 5: Correction route main.dart
- [ ] Tâche 6: _rejectProperty implementation

