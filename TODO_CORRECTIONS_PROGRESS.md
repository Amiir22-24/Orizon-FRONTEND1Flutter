# TODO - Corrections CreatePropertyStepperScreen

## Objectif
Corriger les erreurs identifiées dans l'écran de création/modification de propriété

## Tâches

### 1. Ajouter starRating et total_score dans les données envoyées
- [ ] Inclure le score ORIZON (starRating et total_score) dans propertyData lors de la soumission
- [ ] Calculer le score avant l'envoi avec _calculateOrizonScore()

### 2. Convertir les types de propriété (Français → Anglais)
- [ ] Utiliser le mapping _propertyTypeToEnglish pour convertir le type de propriété
- [ ] Appliquer la conversion avant l'envoi à l'API

### 3. Charger les photos existantes dans _loadPropertyData
- [ ] Charger les photos depuis property.photos vers _selectedPhotos
- [ ] Stocker les URLs des photos existantes pour l'upload

### 4. Vérification finale
- [ ] Tester la soumission d'une nouvelle propriété
- [ ] Tester la modification d'une propriété existante

