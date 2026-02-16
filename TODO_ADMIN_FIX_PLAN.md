# Plan de Correction de la Section Admin - Validations

## Problèmes Identifiés

1. **Dashboard ne charge pas les validations en attente**
   - `AdminDashboardScreen` appelle `fetchDashboard()` mais PAS `fetchPendingValidations()`
   - Donc les compteurs restent à 0

2. **Route `/admin/properties`** pointe vers `AdminPropertiesScreen` (propriétés en attente)
   - Devrait pointer vers `AdminAllPropertiesScreen` pour voir toutes les propriétés
   - Et créer une nouvelle route pour les validations

## Corrections à Appliquer

### 1. Corriger `AdminDashboardScreen.dart`
- [ ] Ajouter `fetchPendingValidations()` dans `initState`
- [ ] Créer un bouton "Voir tout" qui redirige vers l'écran de validation unifié

### 2. Corriger `main.dart`
- [ ] Changer la route `/admin/properties` pour pointer vers `AdminAllPropertiesScreen`
- [ ] Ajouter une nouvelle route `/admin/pending-validations` pour l'écran de validation unifié

### 3. Utiliser `AdminValidationsScreen.dart` (existant mais pas utilisé)
- [ ] L'écran existe avec 3 onglets (Agents, Propriétaires, Propriétés)
- [ ] Il est plus complet que les écrans individuels

## Fichiers à Modifier

1. `lib/features/admin/screens/admin_dashboard_screen.dart`
2. `lib/main.dart`

## Vérification Après Correction

- [ ] Le dashboard affiche les nombres corrects de validations en attente
- [ ] Les boutons "Agents en attente", "Propriétaires en attente", "Propriétés en attente" redirigent vers l'écran de validation
- [ ] L'écran de validation affiche les utilisateurs/propriétés en attente
- [ ] Le bouton "Valider" fonctionne correctement

