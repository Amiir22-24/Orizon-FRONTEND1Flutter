# Plan d'implémentation des fonctionnalités propriétés

## Fonctionnalités à implémenter

### 1. Champ matricule propriétaire dans le formulaire de création
- [ ] Ajouter le champ "Matricule du propriétaire" dans create_property_screen.dart
- [ ] Valider que le matricule est requis
- [ ] Sauvegarder le matricule avec la propriété

### 2. Validation automatique lors de la création
- [ ] Implémenter la logique de validation côté frontend
- [ ] Vérifier tous les champs obligatoires
- [ ] Validation des coordonnées GPS
- [ ] Validation du matricule propriétaire

### 3. Recherche par localisation (5-10km)
- [ ] Améliorer search_screen.dart avec géolocalisation
- [ ] Ajouter filtre de distance
- [ ] Intégrer Google Maps pour la recherche
- [ ] Calculer la distance entre propriétés

### 4. Système d'étoiles automatique
- [ ] Intégrer PropertyRatingDisplay dans property_details_screen.dart
- [ ] Calculer et sauvegarder automatiquement les étoiles lors de création
- [ ] Afficher les étoiles dans les listes de propriétés
- [ ] Mettre à jour property_card.dart avec les étoiles

### 5. Galerie d'images défilante
- [ ] Vérifier property_gallery.dart
- [ ] S'assurer que le défilement fonctionne quand > 1 photo
- [ ] Améliorer l'UX de la galerie

### 6. Visibilité des propriétés
- [ ] Vérifier que toutes les propriétés sont visibles par les clients
- [ ] Tester l'API backend

## État actuel
- ✅ Google Maps picker déjà implémenté
- ✅ Bouton profil propriétaire déjà présent
- ✅ PropertyRatingCalculator déjà créé
- ✅ Modèle Property avec matricule déjà présent

## Priorité d'implémentation
1. Champ matricule dans formulaire
2. Validation automatique
3. Affichage des étoiles
4. Recherche géolocalisée
5. Galerie d'images
6. Tests finaux
