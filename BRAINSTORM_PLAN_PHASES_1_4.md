# 🧠 BRAINSTORMING PLAN - Phases 1-4 ORIZON Mobile

## 📊 ÉTAT ACTUEL DU PROJET

### PHASE 1: Authentification & Profil
| Tâche | État | Fichier |
|-------|------|---------|
| 1.1 forgotPassword | ✅ Fait | auth_service.dart |
| 1.2 resetPassword | ✅ Fait | auth_service.dart |
| 1.3 forgot_password_screen | ✅ Fait | /auth/screens/ |
| 1.4 reset_password_screen | ✅ Fait | /auth/screens/ |
| 1.5 uploadPhoto | ❌ À FAIRE | auth_service.dart |
| 1.6 changePassword | ✅ Fait | auth_service.dart |
| 1.7 profile_screen update | ⚠️ Partiel | /profile/screens/ |

### PHASE 2: Propriétés (Create/Edit)
| Tâche | État | Fichier |
|-------|------|---------|
| 2.1 Property model scoring | ⚠️ Partiel | core/models/property.dart |
| 2.2 PropertyFeature model | ❌ À FAIRE | core/models/ |
| 2.3 createProperty | ✅ Fait | property_service.dart |
| 2.4 updateProperty | ❌ À FAIRE | property_service.dart |
| 2.5 property_form_screen | ✅ Fait | create_property_stepper_screen |
| 2.6 property_images_picker | ❌ À FAIRE | /property/widgets/ |
| 2.7 property_basic_info | ✅ Fait | Stepper étape 2 |
| 2.8 property_location | ✅ Fait | Stepper étape 5 |
| 2.9 property_features_form | ✅ Fait | Étape 3 (CARACTÉRISTIQUES) |
| 2.10 property_pricing | ✅ Fait | Stepper étape 2 |

### PHASE 3: Admin Dashboard
| Tâche | État | Fichier |
|-------|------|---------|
| 3.1 admin_dashboard | ✅ Fait | /admin/screens/ |
| 3.2 admin_properties | ✅ Fait | /admin/screens/ |
| 3.3 admin_users/owners | ✅ Fait | /admin/screens/ |
| 3.4 admin_withdrawals | ❌ À FAIRE | /admin/screens/ |
| 3.5 admin_validations | ❌ À FAIRE | /admin/screens/ |
| 3.6 admin stats widgets | ⚠️ Partiel | - |
| 3.7 admin drawer | ⚠️ Partiel | - |

### PHASE 4: Recherche Avancée
| Tâche | État | Fichier |
|-------|------|---------|
| 4.1 search_screen | ✅ Fait | /search/screens/ |
| 4.2 advanced_search_filters | ❌ À FAIRE | /search/widgets/ |
| 4.3 property_provider filters | ⚠️ Partiel | core/providers/ |
| 4.4 price_range_slider | ❌ À FAIRE | /search/widgets/ |
| 4.5 amenities_filter | ❌ À FAIRE | /search/widgets/ |

---

## 🎯 TÂCHES PRIORITAIRES À COMPLÉTER

### PRIORITÉ 1: Phase 1 - Upload Photo
```
1. Ajouter uploadPhoto() dans auth_service.dart
2. Créer méthode uploadProfilePhoto() avec multipart/form-data
3. Intégrer dans profile_screen.dart
```

### PRIORITÉ 2: Phase 2 - Update Property
```
1. Ajouter updateProperty() dans property_service.dart
2. Créer méthode updateProperty() avec PUT /properties/{id}
3. Intégrer avec create_property_stepper_screen.dart (mode édition)
```

### PRIORITÉ 3: Phase 3 - Admin Validations & Withdrawals
```
1. Créer admin_validations_screen.dart
2. Créer admin_withdrawals_screen.dart
3. Créer admin_drawer.dart avec navigation complète
```

### PRIORITÉ 4: Phase 4 - Recherche Avancée Widgets
```
1. Créer advanced_search_filters.dart
2. Créer price_range_slider.dart
3. Créer amenities_filter.dart
4. Mettre à jour property_provider.dart avec filtres avancés
```

---

## 📝 PLAN D'IMPLÉMENTATION DÉTAILLÉ

### TÂCHE 1: uploadPhoto dans AuthService
```dart
// Méthode à ajouter dans auth_service.dart
Future<Map<String, dynamic>> uploadPhoto(File imageFile) async {
  // Utiliser ApiService avec multipart
  // Endpoint: POST /auth/upload-photo
  // Retour: {'success': true, 'photo_url': '...'}
}
```

### TÂCHE 2: updateProperty dans PropertyService
```dart
// Méthode à ajouter dans property_service.dart
Future<Property> updateProperty(int id, Map<String, dynamic> data) async {
  // PUT /properties/{id}
  // Retourne Property mise à jour
}
```

### TÂCHE 3: Admin Validations Screen
```dart
// Fichier: lib/features/admin/screens/admin_validations_screen.dart
// - Liste des propriétés en attente de validation
// - Boutons: Valider, Rejeter
// - Vue détails avec photos
```

### TÂCHE 4: Admin Withdrawals Screen
```dart
// Fichier: lib/features/admin/screens/admin_withdrawals_screen.dart
// - Liste des demandes de retrait
// - Statut: En attente, Approuvé, Rejeté
// - Actions admin
```

### TÂCHE 5: Advanced Search Filters
```dart
// Fichier: lib/features/search/widgets/advanced_search_filters.dart
// - Slider prix (min/max)
// - Filtre étoiles (1-5)
// - Filtre équipements (checkbox)
// - Filtre superficie
```

---

## 🔗 DÉPENDANCES ENTRE TÂCHES

```
uploadPhoto → profile_screen.dart (mise à jour)
updateProperty → create_property_stepper_screen (mode édition)
admin_validations → admin_service.dart (méthodes API manquantes)
advanced_search → property_provider.dart (setFilters mise à jour)
```

---

## ✅ LISTE DE VÉRIFICATION

Avant de commencer:
- [x] Analyser auth_service.dart existant
- [x] Analyser property_service.dart existant
- [x] Analyser search_screen.dart existant
- [x] Vérifier admin_dashboard_screen.dart existant

Après implémentation:
- [ ] Tester uploadPhoto avec vraie image
- [ ] Tester updateProperty avec données réelles
- [ ] Tester advanced_search avec filtres multiples
- [ ] Vérifier navigation admin drawer

---

## 🚀 ORDRE D'EXÉCUTION

1. **uploadPhoto** - Plus simple, confiance élevée
2. **updateProperty** - Similar à createProperty
3. **admin_validations** - Besoin de admin_service méthodes
4. **admin_withdrawals** - Besoin de admin_service méthodes
5. **advanced_search_widgets** - UI pur, dépendance property_provider

---

*Plan créé le: $(date)*
*Statut: PRÊT POUR VALIDATION*

