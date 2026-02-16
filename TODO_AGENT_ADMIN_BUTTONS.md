# TODO: Ajout des boutons CRUD pour les Agents et Admin

## Objectif
Ajouter les boutons d'enregistrement (création), modification et suppression des propriétés sur les pages des agents et de l'admin.

---

## Fichiers à créer

### 1. Agent - Écran des propriétés
- [ ] `lib/features/agent/screens/agent_properties_screen.dart`
  - Liste des propriétés de l'agent
  - Bouton FloatingActionButton pour ajouter une propriété
  - Boutons Modifier et Supprimer sur chaque carte de propriété

### 2. Agent - Tableau de bord
- [ ] `lib/features/agent/screens/agent_dashboard_screen.dart`
  - Vue d'ensemble des statistiques de l'agent
  - Accès rapide aux propriétés
  - Navigation vers agent_properties_screen.dart

### 3. Agent - Widget de carte propriété
- [ ] `lib/features/agent/widgets/agent_property_card.dart`
  - Carte de propriété avec boutons Modifier/Supprimer

---

## Fichiers à modifier

### 4. Admin - Toutes les propriétés
- [ ] `lib/features/admin/screens/admin_all_properties_screen.dart` (nouveau)
  - Liste de toutes les propriétés
  - Boutons Modifier et Supprimer pour chaque propriété

### 5. Admin - Dashboard mis à jour
- [ ] `lib/features/admin/screens/admin_dashboard_screen.dart`
  - Ajouter navigation vers admin_all_properties_screen.dart

### 6. AdminProvider
- [ ] `lib/core/providers/admin_provider.dart`
  - Ajouter méthode `fetchAllProperties()`
  - Ajouter méthode `deleteProperty()`

### 7. AdminService
- [ ] `lib/core/services/admin_service.dart`
  - Ajouter méthode `getAllProperties()`
  - Ajouter méthode `deleteProperty()`

---

## Services/API Backend nécessaires

### AgentService (existe déjà)
- ✅ `getProperties()` - Lister les propriétés
- ✅ `createProperty()` - Créer une propriété
- ✅ `updateProperty()` - Modifier une propriété
- ✅ `deleteProperty()` - Supprimer une propriété

### AdminService (à ajouter)
- À implémenter côté backend:
  - `GET /admin/properties` - Liste toutes les propriétés
  - `DELETE /admin/properties/{id}` - Supprime une propriété
  - `PUT /admin/properties/{id}` - Modifie une propriété

---

## Plan d'implémentation

1. Créer la structure des dossiers agent
2. Créer AgentDashboardScreen
3. Créer AgentPropertiesScreen avec les boutons CRUD
4. Créer AgentPropertyCard avec les boutons Modifier/Supprimer
5. Créer AdminAllPropertiesScreen
6. Mettre à jour AdminDashboard pour la navigation
7. Mettre à jour AdminProvider avec les méthodes nécessaires
8. Mettre à jour AdminService avec les méthodes API nécessaires

---

## Notes

- L'écran de création de propriété existe déjà: `create_property_screen.dart`
- Pour la modification, réutiliser `CreatePropertyScreen` avec le paramètre `property`
- Les dialogues de confirmation seront utilisés pour la suppression

