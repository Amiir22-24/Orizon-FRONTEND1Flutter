# TODO: Implémentation des Fonctionnalités Propriétés

## 🎯 Objectif
Implémenter les fonctionnalités demandées pour la gestion des propriétés avec :
- Sélecteur de lieu Google Maps
- Intégration matricule propriétaire avec profil
- Auto-validation des propriétés
- Recherche par localisation (rayon 5-10 km)
- Système de notation 5 étoiles automatique
- Galerie auto-défilante

---

## Phase 1: Google Maps Place Picker
- [ ] 1.1 Créer le widget GoogleMapsPlacePicker
- [ ] 1.2 Ajouter le bouton "Sélectionner sur la carte" dans create_property_with_owner_screen.dart
- [ ] 1.3 Ajouter le bouton dans create_property_screen.dart
- [ ] 1.4 Ajouter le bouton dans create_property_stepper_screen.dart
- [ ] 1.5 Intégrer la carte avec Flutter Google Maps
- [ ] 1.6 Implémenter la sélection de lieu par tap
- [ ] 1.7 Remplir automatiquement latitude/longitude/adresse

## Phase 2: Profil Propriétaire
- [ ] 2.1 Créer OwnerProfileScreen (si inexistant)
- [ ] 2.2 Ajouter le bouton "Voir le propriétaire" dans property_details_screen.dart
- [ ] 2.3 Implémenter la navigation vers le profil du propriétaire
- [ ] 2.4 Afficher les infos : nom, téléphone, email, matricule

## Phase 3: Auto-validation
- [ ] 3.1 Vérifier que createProperty définit status: 'validated'
- [ ] 3.2 Vérifier que star_rating est calculé automatiquement
- [ ] 3.3 S'assurer que les propriétés validées sont visibles par tous
- [ ] 3.4 Ajouter un indicateur visuel de validation

## Phase 4: Recherche par Localisation
- [ ] 4.1 Améliorer SearchScreen avec filtre de distance
- [ ] 4.2 Ajouter la recherche par nom de lieu (autocomplete)
- [ ] 4.3 Implémenter le calcul de distance GPS (Haversine)
- [ ] 4.4 Ajouter le sélecteur de rayon (5-10 km)
- [ ] 4.5 Afficher les propriétés dans le rayon choisi
- [ ] 4.6 Trier par distance croissante

## Phase 5: Système d'étoiles
- [ ] 5.1 Vérifier PropertyRatingCalculator
- [ ] 5.2 Afficher les étoiles dans property_card.dart
- [ ] 5.3 Afficher les étoiles dans property_details_screen.dart
- [ ] 5.4 Tester le calcul automatique d'étoiles

## Phase 6: Galerie Auto-défilante
- [ ] 6.1 Vérifier PropertyGallery pour auto-scroll
- [ ] 6.2 S'assurer que l'auto-scroll fonctionne dès 2+ photos
- [ ] 6.3 Ajouter des contrôles manuels (précédent/suivant)
- [ ] 6.4 Améliorer l'indicateur de position (dots)

---

## 📁 Fichiers à Modifier

### Services
- [ ] `lib/core/services/google_maps_service.dart`
- [ ] `lib/core/services/property_service.dart`
- [ ] `lib/core/services/agent_service.dart`

### Écrans de Création
- [ ] `lib/features/property/screens/create_property_screen.dart`
- [ ] `lib/features/property/screens/create_property_stepper_screen.dart`
- [ ] `lib/features/property/screens/create_property_with_owner_screen.dart`

### Écrans de Détails
- [ ] `lib/features/property_details/screens/property_details_screen.dart`
- [ ] `lib/features/search/screens/search_screen.dart`

### Widgets
- [ ] `lib/features/property_details/widgets/property_gallery.dart`
- [ ] `lib/features/home/widgets/property_card.dart`

---

## 📦 Nouveaux Fichiers à Créer

- [ ] `lib/features/property/widgets/google_maps_place_picker.dart`
- [ ] `lib/features/profile/screens/owner_profile_screen.dart`

---

## ✅ Vérifications Required

1. **Google Maps API Key** - Vérifier dans android/app/src/main/AndroidManifest.xml
2. **Dépendances pubspec.yaml** - flutter_google_maps, etc.
3. **Permissions** - ACCESS_FINE_LOCATION, ACCESS_COARSE_LOCATION

---

## 🔧 Commandes de Test

```bash
# Rebuild après modifications
flutter clean
flutter pub get
flutter run
```

---

**Créé le :** ${new Date().toLocaleDateString('fr-FR')}
**Priorité :** Haute
**Statut :** En attente de début

