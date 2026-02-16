# BRAINSTORM PLAN - Propriétés et Fonctionnalités Complémentaires

## 📋 Analyse des Exigences de l'Utilisateur

### 1. Géolocalisation Google Maps
- **Exigence**: Changer les coordonnées GPS via sélection de lieu sur Google Maps
- **Statut Actuel**: Champs latitude/longitude en saisie manuelle
- **Solution**: Intégration Google Places Autocomplete + Maps Static API

### 2. Matricule Propriétaire
- **Exigence**: Insérer matricule lors de création + voir profil propriétaire
- **Statut Actuel**: 
  - `create_property_with_owner_screen.dart` a déjà la vérification matricule
  - `Property` model a `ownerMatricule` field
  - `property_info.dart` affiche déjà matricule
- **Manquant**: Écran profil propriétaire accessible

### 3. Validation Automatique
- **Exigence**: Validation automatique lors de la création
- **Statut Actuel**: `PropertyService.createProperty()` met déjà `status: 'validated'`

### 4. Visibilité pour Tous
- **Exigence**: Propriétés visibles par tous les clients
- **Statut Actuel**: `PropertyProvider.fetchProperties()` charge les propriétés validées

### 5. Recherche par Localisation
- **Exigence**: 
  - Rechercher par nom de lieu
  - Rechercher par Google Maps (5-10km autour)
- **Statut Actuel**: 
  - `PropertyService` a `getNearbyProperties()` et `searchByLocation()`
  - `search_screen.dart` existe mais basique
- **Amélioration**: Ajouter géolocalisation + filtres distance

### 6. Système de Notation Étoiles
- **Exigence**: 5 étoiles basées sur équipements
- **Statut Actuel**: 
  - `PropertyRatingCalculator` existe avec logique complète
  - `PropertyService.calculateStarRating()` тоже
- **Manquant**: Affichage étoiles dans détails propriété

### 7. Défilement Auto Images
- **Exigence**: Images défilent automatiquement si >1 photo
- **Statut Actuel**: `PropertyGallery` a auto-scroll
- **Correction**: Conditionner au nombre de photos

---

## 🔧 Plan d'Implémentation Détaillé

### PHASE 1: Géolocalisation Google Maps
**Fichiers à modifier:**
1. `android/app/src/main/AndroidManifest.xml` - Ajouter permissions
2. `pubspec.yaml` - Ajouter `google_places_flutter` ou similaire
3. `lib/features/property/screens/create_property_screen.dart` - Remplacer TextField GPS par bouton maps
4. `lib/features/property/screens/create_property_with_owner_screen.dart` - Même modif

**Nouveaux fichiers:**
- `lib/core/services/google_maps_service.dart` - Service pour Google Places API

### PHASE 2: Profil Propriétaire
**Fichiers à créer:**
- `lib/features/owner/screens/owner_public_profile_screen.dart` - Écran profil public

**Fichiers à modifier:**
- `lib/features/property_details/widgets/property_info.dart` - Ajouter bouton "Voir profil"
- `lib/features/property_details/screens/property_details_screen.dart` - Navigation vers profil

### PHASE 3: Recherche Améliorée
**Fichiers à modifier:**
1. `lib/features/search/screens/search_screen.dart` - Ajouter:
   - Barre de recherche lieux
   - Bouton "Utiliser ma position"
   - Filtre distance (5-10 km)
   - Tri par distance

2. `lib/core/providers/property_provider.dart` - Ajouter:
   - Filtre `latitude`, `longitude`, `radiusKm`
   - Méthode `searchByLocationAndDistance()`

### PHASE 4: Affichage Note Étoiles
**Fichiers à modifier:**
1. `lib/features/property_details/widgets/property_info.dart` - Afficher `PropertyRatingDisplay`
2. `lib/features/home/widgets/property_card.dart` - Afficher étoiles dans carte
3. `lib/features/property_details/screens/property_details_screen.dart` - Vérifier affichage rating

### PHASE 5: Correction Auto-scroll Images
**Fichiers à modifier:**
1. `lib/features/property_details/widgets/property_gallery.dart`:
   - Conditionner auto-scroll à `photos.length > 1`
   - ou `allPhotos.length > 1`

---

## 📁 Structure des Fichiers

### Nouveaux fichiers à créer:
```
lib/
├── core/
│   └── services/
│       └── google_maps_service.dart
├── features/
│   ├── owner/
│   │   └── screens/
│   │       └── owner_public_profile_screen.dart
│   └── search/
│       └── widgets/
│           └── location_search_bar.dart
```

### Fichiers à modifier:
```
lib/
├── android/app/src/main/AndroidManifest.xml
├── pubspec.yaml
├── features/
│   ├── property/
│   │   ├── screens/
│   │   │   ├── create_property_screen.dart
│   │   │   └── create_property_with_owner_screen.dart
│   │   └── widgets/
│   │       └── google_maps_location_picker.dart
│   ├── property_details/
│   │   ├── screens/
│   │   │   └── property_details_screen.dart
│   │   └── widgets/
│   │       ├── property_gallery.dart
│   │       └── property_info.dart
│   ├── search/
│   │   └── screens/
│   │       └── search_screen.dart
│   └── home/
│       └── widgets/
│           └── property_card.dart
└── core/
    └── providers/
        └── property_provider.dart
```

---

## 🔄 Dépendances à Ajouter (pubspec.yaml)

```yaml
dependencies:
  google_places_flutter: ^2.0.0  # Pour Google Places Autocomplete
  geolocator: ^10.0.0           # Pour obtenir position actuelle
  geocoding: ^2.0.0             # Pour géocodage adresse->coordonnées
```

---

## 📝 Checklist d'Implémentation

### Tâche 1: Google Maps Location Picker
- [ ] Ajouter dépendances pubspec
- [ ] Configurer AndroidManifest avec API key placeholder
- [ ] Créer GoogleMapsService
- [ ] Créer widget GoogleMapsLocationPicker
- [ ] Intégrer dans create_property_screen.dart
- [ ] Intégrer dans create_property_with_owner_screen.dart

### Tâche 2: Owner Public Profile
- [ ] Créer OwnerPublicProfileScreen
- [ ] Ajouter route dans main.dart
- [ ] Modifier PropertyInfo pour bouton profil
- [ ] Modifier PropertyDetailsScreen navigation

### Tâche 3: Search with Location
- [ ] Ajouter filtre distance dans PropertyProvider
- [ ] Implémenter recherche par nom de lieu
- [ ] Implémenter géolocalisation actuelle
- [ ] Ajouter filtre 5-10km dans SearchScreen
- [ ] Améliorer UI SearchScreen

### Tâche 4: Star Rating Display
- [ ] Vérifier PropertyRatingDisplay dans PropertyInfo
- [ ] Ajouter stars dans PropertyCard (home)
- [ ] Tester calcul automatique des étoiles

### Tâche 5: Photo Auto-scroll Fix
- [ ] Modifier PropertyGallery condition auto-scroll
- [ ] Tester avec 1 photo (pas de scroll)
- [ ] Tester avec >1 photo (scroll actif)

---

## 🚀 Ordre de Priorité

1. **Google Maps Location Picker** - Amélioration UX critique
2. **Recherche avec Géolocalisation** - Fonctionnalité поиска
3. **Owner Public Profile** - Complément matricule existant
4. **Star Rating Display** - Amélioration visuelle
5. **Auto-scroll Fix** - Correction bug mineurs

---

## 📌 Notes Techniques

### Google Maps API Key
- Nécessaire: Google Places API + Maps Static API
- Configurer dans `android/app/src/main/AndroidManifest.xml`
- Utiliser placeholder `{YOUR_API_KEY}` pour sécurité

### Géolocalisation
- Vérifier permissions `ACCESS_FINE_LOCATION` avant utilisation
- Fallback: saisie manuelle si permission refusée

### Backend Requirements
- Endpoint `/properties/nearby` doit supporter `latitude`, `longitude`, `radius`
- Endpoint `/properties/search` doit supporter recherche par ville/quartier

---

*Plan créé le: Pour implémentation immédiate*
*Statut: Prêt pour développement*

