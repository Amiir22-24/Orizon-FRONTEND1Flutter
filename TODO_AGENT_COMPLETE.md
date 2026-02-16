# 📋 Plan de Complétion - Section Agent ORIZON

## 🎯 Objectif
Compléter la section Agent pour respecter à 100% les spécifications du document "# Fonctionnalités des Sections"

---

## 📝 TÂCHES À FAIRE

### ✅ Déjà Fait
- [x] Modèles: Commission, Territory, AgentPerformance
- [x] AgentService (toutes les méthodes API)
- [x] AgentProvider (fetchCommissions, fetchTerritories, fetchPerformance)
- [x] AgentCommissionsScreen
- [x] AgentPropertiesScreen

---

### 🚀 TÂCHE 1: Améliorer AgentDashboardScreen
- [ ] Ajouter boutons dans "Actions Rapides":
  - [ ] "Mes Commissions" → Navigation vers AgentCommissionsScreen
  - [ ] "Mes Territoires" → Navigation vers AgentTerritoriesScreen
  - [ ] "Mes Performances" → Navigation vers AgentPerformanceScreen
- [ ] Ajouter cartes statistiques supplémentaires:
  - [ ] "Total Vues Propriétés"
  - [ ] "Total Commissions"
  - [ ] "Zone Géographique"

### 🚀 TÂCHE 2: Créer AgentTerritoriesScreen
- [ ] Créer `lib/features/agent/screens/agent_territories_screen.dart`
- [ ] Liste des zones géographiques assignées
- [ ] Bouton "+" pour ajouter nouvelle zone
- [ ] Dialog/formulaire ajout territoire (ville, région, quartier)
- [ ] Supprimer territoire (swipe ou icône)

### 🚀 TÂCHE 3: Créer AgentPerformanceScreen
- [ ] Créer `lib/features/agent/screens/agent_performance_screen.dart`
- [ ] Stats cards: propriétés, validées, en attente, vues, conversions
- [ ] Graphique évolution mensuelle (fl_chart ou simple bar chart)
- [ ] Sélecteur de période (mois/trimestre/année)
- [ ] Top propriétés les plus vues
- [ ] Tendance des gains

### 🚀 TÂCHE 4: Mettre à jour les Routes
- [ ] Ajouter routes dans main.dart:
  - `/agent/commissions`
  - `/agent/territories`
  - `/agent/performance`

### 🚀 TÂCHE 5: Améliorer CreatePropertyScreen (Stepper 7 étapes)
- [ ] Réorganiser en étapes avec Stepper
- [ ] Étape 1: Catalogue et Type (existant)
- [ ] Étape 2: Informations générales (existant)
- [ ] **ÉTAPE 3: CARACTÉRISTIQUES DÉTAILLÉES (NOUVEAU)**
  - [ ] Construction: Murs, Toit, Fenêtres, Sol
  - [ ] Services: Eau, Électricité, Climatisation
  - [ ] Sécurité: Type sécurité, Clôture
  - [ ] Localisation: Quartier, Valeur marché, Risque inondation
  - [ ] Afficher Score ORIZON en temps réel (étoiles prédites)
- [ ] Étape 4: Équipements disponibles
- [ ] Étape 5: Localisation (Adresse, Ville, GPS)
- [ ] Étape 6: Photos et Documents
- [ ] Étape 7: Prévisualisation et Soumission

---

## 📁 Fichiers à créer:
- `lib/features/agent/screens/agent_territories_screen.dart`
- `lib/features/agent/screens/agent_performance_screen.dart`

## 📁 Fichiers à modifier:
- `lib/features/agent/screens/agent_dashboard_screen.dart`
- `lib/main.dart` (routes)

---

## 📊 Structure UI

### Agent Territories Screen:
```
┌─────────────────────────────────┐
│  Mes Territoires          +     │
├─────────────────────────────────┤
│  ┌───────────────────────────┐  │
│  │ 📍 Centre Ville           │  │
│  │ Lomé, Maritime            │  │
│  │ 5 propriétés              │  │
│  │ 🗑️                        │  │
│  └───────────────────────────┘  │
│                                  │
└─────────────────────────────────┘
```

### Agent Performance Screen:
```
┌─────────────────────────────────┐
│  Mes Performances         📊    │
├─────────────────────────────────┤
│  Période: [Ce mois ▼]           │
│                                  │
│  ┌───┐ ┌───┐ ┌───┐ ┌───┐       │
│  │10 │ │8  │ │150│ │75%│       │
│  │Props│ │Val│ │Vues│ │Conv│   │
│  └───┘ └───┘ └───┘ └───┘       │
│                                  │
│  Évolution des gains:            │
│  ▓▓▓▓▓▓▓░░░                     │
│  J  F  M  A  M  J               │
│                                  │
│  Top propriétés:                 │
│  1. Villa Cocody - 45 vues       │
│  2. Appartement - 32 vues        │
└─────────────────────────────────┘
```

---

## 🎨 Structure Stepper - CreatePropertyScreen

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

### Étape 3: Caractéristiques détaillées (Calcul Score ORIZON)
- **Construction (Murs, Toit, Fenêtres, Sol)**
- **Services (Eau, Électricité, Climatisation)**
- **Sécurité (Type sécurité, Clôture)**
- **Localisation (Quartier, Valeur marché)**
- **Affichage Score ORIZON en temps réel (étoiles prédites)**

### Étape 4: Équipements
- Garage, Jardin, Piscine
- Ascenseur, Balcon, Terrasse
- Cuisine équipée, Meublé

### Étape 5: Localisation
- Adresse complète *
- Ville *
- Région *
- Quartier *
- Coordonnées GPS (lat/long)

### Étape 6: Photos
- Upload photos principales
- Sélection photo principale

### Étape 7: Prévisualisation
- Aperçu avant validation
- Soumettre pour validation admin
- ou Sauvegarder comme brouillon

---

## 📋 Ordre de Priorité

1. **CRITIQUE** - AgentDashboardScreen enrichi + navigation
2. **CRITIQUE** - Routes main.dart
3. **HAUTE** - AgentTerritoriesScreen
4. **HAUTE** - AgentPerformanceScreen
5. **MOYENNE** - CreatePropertyScreen Stepper

