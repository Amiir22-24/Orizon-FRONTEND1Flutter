# 📋 Plan de Complétion Section Agent - 100%

## Objectif
Compléter la section Agent pour respecter à 100% les spécifications du plan.

---

## ✅ Déjà Fait (67%)

- [x] AgentDashboardScreen (complet)
- [x] AgentCommissionsScreen (complet)
- [x] AgentTerritoriesScreen (complet)
- [x] AgentProvider (toutes méthodes)
- [x] AgentService (API complet)
- [x] Modèles (Commission, Territory, AgentPerformance)

---

## 🚀 TÂCHES À FAIRE (33%)

### 📝 ÉTAPE 1: Créer AgentPerformanceScreen
- [ ] Créer `lib/features/agent/screens/agent_performance_screen.dart`
- [ ] Stats cards: propriétés, validées, en attente, vues, conversions
- [ ] Graphique évolution mensuelle
- [ ] Sélecteur de période (mois/trimestre/année)
- [ ] Top propriétés les plus vues
- [ ] Tendance des gains

### 📝 ÉTAPE 2: Ajouter Routes dans main.dart
- [ ] Ajouter `/agent/dashboard`
- [ ] Ajouter `/agent/commissions`
- [ ] Ajouter `/agent/territories`
- [ ] Ajouter `/agent/performance`
- [ ] Ajouter `/agent/properties`

### 📝 ÉTAPE 3: Créer Stepper CreatePropertyScreen
- [ ] Créer `lib/features/property/screens/create_property_stepper_screen.dart`
- [ ] Étape 1: Catalogue et Type
- [ ] Étape 2: Informations générales
- [ ] Étape 3: Caractéristiques détaillées (Score ORIZON)
- [ ] Étape 4: Équipements
- [ ] Étape 5: Localisation
- [ ] Étape 6: Photos
- [ ] Étape 7: Prévisualisation

---

## 📁 Fichiers à créer:

### 1. AgentPerformanceScreen
```
lib/features/agent/screens/agent_performance_screen.dart
```

### 2. CreatePropertyStepperScreen
```
lib/features/property/screens/create_property_stepper_screen.dart
```

### 3. Mise à jour main.dart
```
lib/main.dart (ajouter routes agent)
```

---

## 📊 Structure UI - AgentPerformanceScreen

```
┌─────────────────────────────────────────┐
│  Mes Performances           [📊 Période]│
├─────────────────────────────────────────┤
│                                         │
│  ┌───┐ ┌───┐ ┌───┐ ┌───┐ ┌───┐        │
│  │10 │ │8  │ │2  │ │150│ │75%│        │
│  │Tot│ │Val│ │Att│ │Vues│ │Conv│       │
│  └───┘ └───┘ └───┘ └───┘ └───┘        │
│                                         │
│  Évolution des gains:                   │
│  ▓▓▓▓▓▓▓░░░░░░                         │
│  J  F  M  A  M  J                       │
│                                         │
│  Top propriétés:                        │
│  1. Villa Cocody - 45 vues              │
│  2. Appartement - 32 vues               │
│  3. Bureau - 28 vues                    │
│                                         │
└─────────────────────────────────────────┘
```

---

## 📊 Structure Stepper - 7 Étapes

### Étape 1: Catalogue et Type
- Catalogue [Résidentiel / Commercial / Projet]
- Type de bien (dépend du catalogue)
- Opération [Location / Vente / Bail / Réservation]

### Étape 2: Informations générales
- Titre *
- Description *
- Prix (XOF) *
- Période [Mensuel / Journalier / Annuel]
- Condition [Neuf / Bon état / État moyen / À rénover]

### Étape 3: Caractéristiques détaillées (Score ORIZON)
**Construction (Murs, Toit, Fenêtres, Sol)**
- Murs: béton armé, parpaings, brique
- Toit: tôle, tuiles, plafond staffé
- Fenêtres: ALU/PVC, baie vitrée
- Sol: carrelage, marbre, résine

**Services (Eau, Électricité, Climatisation)**
- Eau: TDE + forage + chauffe-eau (+20 pts)
- Électricité: Normes + groupe
- Clim: AC, Ventilateur, Centrale

**Sécurité (Type sécurité, Clôture)**
- Type: Agent + caméra (+13 pts), Gardien
- Clôture: Électronique, Brique

**Localisation**
- Quartier: Résidentiel (+10 pts)
- Valeur marché: Très élevée

**AFFICHAGE SCORE EN TEMPS RÉEL**
⭐⭐⭐ (3 étoiles) - 54 pts

### Étape 4: Équipements
- Garage, Jardin, Piscine
- Ascenseur, Balcon, Terrasse
- Cuisine équipée, Meublé

### Étape 5: Localisation
- Adresse complète *
- Ville, Région, Quartier *
- Coordonnées GPS

### Étape 6: Photos
- Upload photos principales
- Sélection photo principale

### Étape 7: Prévisualisation
- Aperçu avant validation
- Soumettre pour validation admin
- ou Sauvegarder comme brouillon

---

## 📋 Ordre de Priorité

1. **CRITIQUE** - AgentPerformanceScreen
2. **CRITIQUE** - Routes main.dart
3. **MOYEN** - CreatePropertyStepperScreen

---

## 📈 Progression

```
Étape 1: [ ] AgentPerformanceScreen
Étape 2: [ ] Routes main.dart  
Étape 3: [ ] CreatePropertyStepperScreen

Progression: 0% → 33% → 67% → 100%
```

---

## 🔗 Dépendances

- `fl_chart` pour les graphiques (déjà dans pubspec.yaml?)
- `intl` pour les dates (déjà utilisé)
- `provider` (déjà utilisé)


