# Plan d'Implémentation des Fonctionnalités Manquantes

## Objectif
Implémenter les ~12% de fonctionnalités manquantes pour atteindre 100% de vos exigences.

---

## 📋 LISTE DES TÂCHES PAR PRIORITÉ

### 🚀 PHASE 1: URGENTE (Cette semaine)

#### TÂCHE 1: Système de Notation par Étoiles (1-5)
- **Fichier:** `lib/core/utils/property_rating_calculator.dart` (NOUVEAU)
- **Emplacement usage:** `property_card.dart`, `property_details_screen.dart`
- **Logique:** Calcul automatique basé sur équipements et qualité
- **Dépendances:** Aucune
- **Estimation:** 2-4 heures

#### TÂCHE 2: Auto-Scroll Carrousel Photos
- **Fichier:** `lib/features/property_details/widgets/property_gallery.dart`
- **Fonction:** Défilement automatique si >1 photo
- **Estimation:** 1-2 heures

#### TÂCHE 3: Matricule Auto-Généré Inscription
- **Fichier:** `lib/features/auth/screens/register_screen.dart`
- **Service:** `lib/core/services/auth_service.dart`
- **Format:** `PROP-YYYY-XXXXXX` (ex: PROP-2025-000001)
- **Estimation:** 2-3 heures

---

### 🎯 PHASE 2: IMPORTANTE (Cette mois)

#### TÂCHE 4: Intégration Google Maps - Sélection Lieu
- **Fichiers:**
  - `lib/features/property/widgets/google_maps_picker.dart` (NOUVEAU)
  - `lib/features/property/screens/create_property_screen.dart`
- **Dépendances à ajouter:**
  ```yaml
  google_maps_flutter: ^2.5.0
  geocoding: ^2.1.0
  geolocator: ^11.0.0
  ```
- **Estimation:** 1-2 jours

#### TÂCHE 5: Recherche Proximité (5-10km)
- **Fichier:** `lib/features/search/screens/search_screen.dart`
- **Service:** `lib/core/services/property_service.dart`
- **Fonction:** Afficher propriétés dans un rayon de 5-10km
- **Estimation:** 4-6 heures

#### TÂCHE 6: Profil Propriétaire depuis Propriété
- **Fichier:** `lib/features/property_details/screens/property_details_screen.dart`
- **Fonction:** Bouton pour voir profil du propriétaire
- **Estimation:** 2-3 heures

---

### 📄 PHASE 3: REÇUS PDF

#### TÂCHE 7: Génération Automatique Reçus PDF
- **Fichiers:**
  - `lib/core/utils/receipt_generator.dart` (NOUVEAU)
  - `lib/features/client/screens/client_transactions_screen.dart`
  - `lib/features/owner/screens/owner_transactions_screen.dart`
- **Dépendances:**
  ```yaml
  pdf: ^3.10.4
  printing: ^5.11.0
  ```
- **Estimation:** 4-6 heures

---

## 🔧 DÉTAILS D'IMPLÉMENTATION

### TÂCHE 1: Property Rating Calculator

```dart
// lib/core/utils/property_rating_calculator.dart

class PropertyRatingCalculator {
  /// Calcule la note étoiles (1-5) basée sur les équipements
  static int calculateRating({
    required List<String> amenities,
    required String condition,
    required int surfaceArea,
    required int bedrooms,
    required String city,
  }) {
    int score = 0;
    
    // Score de base selon l'état
    switch (condition) {
      case 'new': score += 20; break;
      case 'good': score += 15; break;
      case 'average': score += 10; break;
      case 'to_renovate': score += 5; break;
    }
    
    // Score selon le nombre de chambres
    score += (bedrooms * 3).clamp(0, 15);
    
    // Score selon la surface (bonus si > 100m²)
    if (surfaceArea > 100) score += 10;
    if (surfaceArea > 200) score += 5;
    
    // Score selon les équipements (3 points par équipement)
    score += (amenities.length * 3).clamp(0, 30);
    
    // Équipements premium
    final premiumAmenities = ['piscine', 'jardin', 'climatisation', 'garage'];
    score += amenities.where((a) => premiumAmenities.contains(a)).length * 5;
    
    // Conversion en étoiles
    return ((score / 65) * 4 + 1).clamp(1, 5).round();
  }
  
  /// Retourne la liste des étoiles visuelles
  static List<IconData> getStars(int rating) {
    return List.generate(5, (index) => 
      index < rating ? Icons.star : Icons.star_border
    );
  }
}
```

### TÂCHE 2: Auto-Scroll Photos

```dart
// Modifier dans property_gallery.dart
PageView.builder(
  scrollDirection: Axis.horizontal,
  controller: _pageController,
  onPageChanged: (index) {
    setState(() => _currentIndex = index);
  },
  // Auto-scroll après 3 secondes si plus d'une photo
  ...
)

// Ajouter Timer dans initState
Timer.periodic(const Duration(seconds: 3), (timer) {
  if (_photos.length > 1 && mounted) {
    final nextPage = (_currentIndex + 1) % _photos.length;
    _pageController.animateToPage(
      nextPage,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }
});
```

### TÂCHE 3: Matricule Auto-Généré

```dart
// Dans auth_service.dart
Future<String> generateOwnerMatricule() async {
  final year = DateTime.now().year;
  final response = await apiService.get('/owners/next-matricule/$year');
  return 'PROP-$year-${response['sequence'].toString().padLeft(6, '0')}';
}

// Dans register_screen.dart
final matricule = await authService.generateOwnerMatricule();
user.matricule = matricule;
```

### TÂCHE 4: Google Maps Picker

```dart
// Nouveau fichier: google_maps_picker.dart
class GoogleMapsPicker extends StatefulWidget {
  final Function(LatLng) onLocationSelected;
  final LatLng? initialPosition;
  
  const GoogleMapsPicker({
    super.key,
    required this.onLocationSelected,
    this.initialPosition,
  });
}

@override
Widget build(BuildContext context) {
  return GoogleMap(
    initialCameraPosition: CameraPosition(
      target: initialPosition ?? const LatLng(6.1725, 1.2314), // Lomé par défaut
      zoom: 14,
    ),
    onTap: (position) => onLocationSelected(position),
    markers: {
      if (_selectedPosition != null)
        Marker(
          markerId: const MarkerId('selected'),
          position: _selectedPosition!,
          draggable: true,
        ),
    },
    // Ajouter SearchBox pour rechercher un lieu
  );
}
```

---

## 📦 DÉPENDANCES À AJOUTER (pubspec.yaml)

```yaml
# Google Maps
google_maps_flutter: ^2.5.0
geocoding: ^2.1.0
geolocator: ^11.0.0

# PDF Generation
pdf: ^3.10.4
printing: ^5.11.0

# Location
flutter_local_notifications: ^16.3.0
```

---

## ORDRE D'IMPLÉMENTATION RECOMMANDÉ

1. **Property Rating Calculator** - Simple, impact visuel immédiat
2. **Auto-Scroll Photos** - Simple, amélioration UX
3. **Matricule Auto** - Simple, fonctionnalité critique
4. **Google Maps** - Complexe, nécessite configuration API
5. **Recherche Proximité** - Moyenne, dépend de Google Maps
6. **Profil Owner depuis Propriété** - Simple
7. **Reçus PDF** - Complexe, dépendances supplémentaires

---

## FICHIERS À CRÉER

```
lib/core/utils/
├── property_rating_calculator.dart    # TÂCHE 1
└── receipt_generator.dart             # TÂCHE 7

lib/features/property/widgets/
└── google_maps_picker.dart            # TÂCHE 4
```

## FICHIERS À MODIFIER

```
lib/features/property_details/widgets/property_gallery.dart      # TÂCHE 2
lib/features/property_details/screens/property_details_screen.dart # TÂCHE 6
lib/features/property/screens/create_property_screen.dart        # TÂCHE 4
lib/features/auth/screens/register_screen.dart                   # TÂCHE 3
lib/features/auth/services/auth_service.dart                     # TÂCHE 3
lib/features/search/screens/search_screen.dart                   # TÂCHE 5
lib/features/client/screens/client_transactions_screen.dart      # TÂCHE 7
lib/features/owner/screens/owner_transactions_screen.dart        # TÂCHE 7
pubspec.yaml                                                    # Dépendances
```

---

*Créé: ${DateTime.now().toString()}*

