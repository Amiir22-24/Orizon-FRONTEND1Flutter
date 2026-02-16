# TODO - Propriétés des Agents et Propriétaires

## Objectif
Permettre à chaque Agent et Propriétaire de voir les propriétés qu'ils ont créées (tous statuts: en attente, validé, rejeté)

## Tâches

### 1. Créer OwnerPropertiesScreen ✅
- [x] Créer `lib/features/owner/screens/owner_properties_screen.dart`
- [x] Adapter la logique de AgentPropertiesScreen pour les propriétaires
- [x] Afficher toutes les propriétés avec filtre par statut

### 2. Ajouter la route dans main.dart ✅
- [x] Ajouter la route `/owner/properties` dans MaterialApp

### 3. Mettre à jour ProfileScreen ✅
- [x] Navigation vers OwnerPropertiesScreen quand l'utilisateur est owner
- [x] Navigation vers AgentPropertiesScreen quand l'utilisateur est agent

### 4. Tester l'intégration
- [ ] Vérifier que les propriétés s'affichent correctement
- [ ] Vérifier le filtrage par statut

## Fichiers créés
- `lib/features/owner/screens/owner_properties_screen.dart`

## Fichiers modifiés
- `lib/main.dart`
- `lib/features/profile/screens/profile_screen.dart`

