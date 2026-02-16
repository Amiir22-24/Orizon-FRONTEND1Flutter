# TODO - Corrections CreatePropertyStepperScreen

## Erreurs identifiées et corrections à apporter

### 1. Contrôleurs non disposés
- [x] Ajouter `_latitudeController`, `_longitudeController` et `_floorsController` dans dispose()

### 2. starRating non envoyé au serveur
- [x] Ajouter `starRating` et `total_score` dans les données de la propriété lors de la soumission

### 3. Incompatibilité des noms de types (français/anglais)
- [x] Créer un mapping entre les types français (UI) et anglais (API/Backend)
- [x] Convertir les types lors de l'envoi des données

### 4. _loadPropertyData - Photos non chargées
- [x] Corriger la méthode pour charger les photos existantes

### 5. Uniformisation des données envoyées
- [x] S'assurer que toutes les données sont correctement formatées pour l'API

