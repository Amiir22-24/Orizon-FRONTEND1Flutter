# Plan d'Implémentation des Propriétés

## État Actuel des Fonctionnalités

### ✅ Déjà Implémenté :
1. **Vérification Matricule** - `create_property_with_owner_screen.dart`
2. **Service Google Maps** - `google_maps_service.dart`
3. **Calculateur d'étoiles** - `property_rating_calculator.dart`
4. **Galerie auto-défilante** - `property_gallery.dart`
5. **Recherche à proximité** - `property_service.dart`

### 🔄 À Compléter / Améliorer :

## 1. Sélecteur de Lieu Google Maps (Map Picker)
- [ ] Ajouter un bouton "Sélectionner sur la carte" dans les écrans de création
- [ ] Intégrer une carte interactive avec Flutter Google Maps
- [ ] Permettre la sélection de lieu par tap sur la carte
- [ ] Remplir automatiquement latitude/longitude/adresse

## 2. Bouton Profil Propriétaire
- [ ] Ajouter un bouton "Voir le propriétaire" dans property_details_screen.dart
- [ ] Créer ou utiliser un écran de profil propriétaire existant
- [ ] Afficher les infos : nom, téléphone, email, matricule

## 3. Auto-validation des Propriétés
- [ ] S'assurer que les propriétés sont créées avec `status: 'validated'`
- [ ] Appliquer automatiquement la notation d'étoiles
- [ ] Les propriétés validées seront visibles par tous les clients

## 4. Recherche par Localisation (Rayon 5-10 km)
- [ ] Améliorer l'écran de recherche avec filtre de distance
- [ ] Ajouter la recherche par nom de lieu (ville, quartier)
- [ ] Implémenter le calcul de distance GPS
- [ ] Afficher les propriétés dans un rayon de 5-10 km

## 5. Système d'étoiles (Amélioration)
- [ ] Vérifier que le calcul automatique fonctionne correctement
- [ ] Afficher les étoiles dans la carte de propriété
- [ ] Ajouter le calcul dans property_service.dart

## Fichiers à Modifier :
1. `lib/features/property/screens/create_property_screen.dart`
2. `lib/features/property/screens/create_property_stepper_screen.dart`
3. `lib/features/property/screens/create_property_with_owner_screen.dart`
4. `lib/features/property_details/screens/property_details_screen.dart`
5. `lib/features/search/screens/search_screen.dart`
6. `lib/core/services/property_service.dart`

## Nouveaux Fichiers à Créer :
1. `lib/features/property/widgets/google_maps_place_picker.dart`
2. `lib/features/profile/screens/owner_profile_screen.dart`

---
**Créé le :** ${DATE}
**Statut :** En cours

