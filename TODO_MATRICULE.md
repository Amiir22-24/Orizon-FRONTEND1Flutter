# TODO: Implémentation du Matricule pour les Propriétaires

## Objectif
Permettre aux agents de créer des propriétés en saisissant le matricule du propriétaire au lieu de le sélectionner dans une liste, et permettre aux propriétaires de voir leur matricule après inscription.

## Plan d'implémentation

### Phase 1: Modèles de données
- [x] 1.1 Ajouter le champ `matricule` dans `User.dart`
- [x] 1.2 Ajouter le champ `ownerMatricule` dans `Property.dart`

### Phase 2: Services
- [x] 2.1 Ajouter la méthode `getOwnerByMatricule(String matricule)` dans `AgentService.dart`

### Phase 3: Écrans de création de propriété
- [x] 3.1 Modifier `create_property_with_owner_screen.dart`:
  - Remplacer le sélecteur de propriétaire par un champ de saisie du matricule
  - Rechercher le propriétaire par matricule avant la création
  - Afficher une erreur si le matricule n'existe pas

### Phase 4: Affichage dans le profil
- [x] 4.1 Modifier `profile_screen.dart` pour afficher le matricule du propriétaire

### Phase 5: Affichage après inscription (AMÉLIORATION)
- [x] 5.1 Modifier `register_screen.dart` pour afficher le matricule dans une boîte de dialogue après inscription réussie

### Phase 6: Affichage sur le tableau de bord
- [x] 6.1 Modifier `owner_dashboard_screen.dart` pour afficher le matricule de manière permanente sur le tableau de bord du propriétaire

---

## Progression
- [x] Phase 1 complétée
- [x] Phase 2 complétée
- [x] Phase 3 complétée
- [x] Phase 4 complétée
- [x] Phase 5 complétée (AMÉLIORATION)
- [x] Phase 6 complétée

## Modifications effectuées

### 1. User.dart
- Ajout du champ `matricule` dans la classe User
- Mise à jour du constructeur pour inclure `matricule`
- Mise à jour de `fromJson` et `toJson`

### 2. Property.dart
- Ajout du champ `ownerMatricule` dans la classe Property
- Mise à jour du constructeur pour inclure `ownerMatricule`
- Mise à jour de `fromJson` et `toJson`

### 3. AgentService.dart
- Ajout de la méthode `getOwnerByMatricule(String matricule)` qui appelle l'API `/agent/owners/by-matricule/$matricule`

### 4. create_property_with_owner_screen.dart
- Remplacement du sélecteur de propriétaire (liste déroulante) par un champ de saisie du matricule
- Ajout d'un bouton "Vérifier" pour valider le matricule
- Affichage des informations du propriétaire trouvé
- Message d'erreur si le matricule n'existe pas
- Le champ `owner_id` est automatiquement ajouté aux données de la propriété

### 5. profile_screen.dart
- Ajout de l'affichage du matricule du propriétaire dans l'en-tête du profil (avec une icône badge orange)

### 6. register_screen.dart (AMÉLIORATION - Phase 5)
- Après une inscription réussie, affiche une boîte de dialogue avec le matricule attribué
- Pour les propriétaires: Affiche "Votre matricule" avec le numéro (ex: PROP-2025-000001) et une note de conservation
- Pour les agents: Affiche "Votre numéro d'enregistrement" avec le numéro
- Les utilisateurs réguliers sont redirigés vers la page de connexion sans affichage spécial
- Le matricule est affiché dans un cadre orange/bleu avec une taille de police importante pour faciliter la copie

### 7. owner_dashboard_screen.dart (Phase 6)
- Ajout d'une carte dédiée au matricule sur le tableau de bord du propriétaire
- La carte affiche:
  - Une icône de badge en orange
  - Le label "Votre Matricule"
  - Le numéro de matricule en grand (22px, gras, couleur orange)
  - Une note explicative: "Conservez ce numéro pour la création de vos biens"
  - Un bouton de copie pour faciliter la récupération du matricule
- La carte est affichée uniquement si l'utilisateur a un matricule assigné
- Style: Fond orange clair (orange[50]) avec une bordure orange

## Note importante
L'API backend doit implémenter l'endpoint `GET /agent/owners/by-matricule/{matricule}` qui retourne le propriétaire correspondant au matricule.

