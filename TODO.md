# TODO - ORIZON Mobile Implementation

## 🎯 Objectif
Implémenter les 5 fonctionnalités manquantes :
1. Créer/Modifier Propriété (Agent/Owner)
2. Admin Dashboard complet
3. Mot de passe oublié
4. Recherche avancée
5. Gestion des Inquiries

---

## 📝 Tâches à Accomplir

### PHASE 1: Authentification & Profil
- [ ] 1.1 Ajouter forgotPassword dans auth_service.dart
- [ ] 1.2 Ajouter resetPassword dans auth_service.dart
- [ ] 1.3 Créer forgot_password_screen.dart
- [ ] 1.4 Créer reset_password_screen.dart
- [ ] 1.5 Ajouter uploadPhoto dans auth_service.dart
- [ ] 1.6 Ajouter changePassword dans auth_service.dart
- [ ] 1.7 Mettre à jour profile_screen.dart

### PHASE 2: Propriétés (Create/Edit)
- [ ] 2.1 Enrichir Property model avec champs scoring
- [ ] 2.2 Créer PropertyFeature model
- [ ] 2.3 Ajouter createProperty dans property_service.dart
- [ ] 2.4 Ajouter updateProperty dans property_service.dart
- [ ] 2.5 Créer property_form_screen.dart
- [ ] 2.6 Créer property_images_picker.dart widget
- [ ] 2.7 Créer property_basic_info.dart widget
- [ ] 2.8 Créer property_location.dart widget
- [ ] 2.9 Créer property_features_form.dart widget
- [ ] 2.10 Créer property_pricing.dart widget

### PHASE 3: Admin Dashboard
- [ ] 3.1 Créer admin_dashboard_screen.dart
- [ ] 3.2 Créer admin_properties_screen.dart
- [ ] 3.3 Créer admin_users_screen.dart
- [ ] 3.4 Créer admin_withdrawals_screen.dart
- [ ] 3.5 Créer admin_validations_screen.dart
- [ ] 3.6 Créer admin stats widgets
- [ ] 3.7 Créer admin navigation drawer

### PHASE 4: Recherche Avancée
- [ ] 4.1 Mettre à jour search_screen.dart
- [ ] 4.2 Créer advanced_search_filters.dart widget
- [ ] 4.3 Ajouter filtres supplémentaires dans property_provider
- [ ] 4.4 Créer price_range_slider.dart widget
- [ ] 4.5 Créer amenities_filter.dart widget

### PHASE 5: Inquiries (Demandes)
- [ ] 5.1 Créer Inquiry model
- [ ] 5.2 Créer inquiry_service.dart
- [ ] 5.3 Créer inquiry_provider.dart
- [ ] 5.4 Créer inquiries_screen.dart
- [ ] 5.5 Créer inquiry_detail_screen.dart
- [ ] 5.6 Créer inquiry_tile.dart widget

---

## 📦 Fichiers à Créer

```
lib/core/
├── models/
│   ├── property_feature.dart
│   └── inquiry.dart
├── services/
│   └── inquiry_service.dart
└── providers/
    └── inquiry_provider.dart

lib/features/
├── auth/
│   └── screens/
│       ├── forgot_password_screen.dart
│       └── reset_password_screen.dart
├── property/
│   ├── screens/
│   │   ├── property_form_screen.dart
│   │   └── property_images_picker.dart
│   └── widgets/
│       ├── property_basic_info.dart
│       ├── property_location.dart
│       ├── property_features_form.dart
│       └── property_pricing.dart
├── admin/
│   ├── screens/
│   │   ├── admin_dashboard_screen.dart
│   │   ├── admin_properties_screen.dart
│   │   ├── admin_users_screen.dart
│   │   ├── admin_withdrawals_screen.dart
│   │   └── admin_validations_screen.dart
│   └── widgets/
│       ├── admin_stats_card.dart
│       ├── admin_drawer.dart
│       └── validation_action_buttons.dart
├── search/
│   ├── screens/
│   │   └── search_screen.dart (mise à jour)
│   └── widgets/
│       ├── advanced_search_filters.dart
│       ├── price_range_slider.dart
│       └── amenities_filter.dart
└── inquiries/
    ├── screens/
    │   ├── inquiries_screen.dart
    │   └── inquiry_detail_screen.dart
    └── widgets/
        └── inquiry_tile.dart
```

---

## 📊 Progression

```
Phase 1: Auth & Profil      [00/07]
Phase 2: Propriétés         [00/10]
Phase 3: Admin Dashboard    [00/07]
Phase 4: Recherche Avancée  [00/05]
Phase 5: Inquiries          [00/06]

Total: 35 tâches
```

---

## 🚀 Démarrage

Date de début: $(date)
Statut: EN COURS

