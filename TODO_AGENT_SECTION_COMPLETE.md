# 📋 Plan d'Implémentation Complète - Section Agent ORIZON

## Objectif
Compléter la section Agent pour respecter à 100% les spécifications du document "# Fonctionnalités des Sections - Frontend Flutter ORIZON"

---

## 🎯 TÂCHES À FAIRE

### ✅ CE QUI EST DÉJÀ FAIT:
- AgentProvider (avec fetchCommissions, fetchTerritories, fetchPerformance)
- AgentService (toutes les méthodes API)
- Modèles: Commission, CommissionSummary, Territory, AgentPerformance, MonthlyData, TopProperty
- Agent Dashboard Screen (basic)
- Agent Properties Screen
- Calculate Property Score (ORIZON scoring system)

### ❌ CE QUI RESTE À FAIRE:

---

## 📝 ÉTAPE 1: Créer Agent Commissions Screen
- [ ] Créer `lib/features/agent/screens/agent_commissions_screen.dart`
- [ ] Afficher résumé financier (Total gains, En attente, Payé)
- [ ] Tableau des commissions avec filtre par statut
- [ ] Carte de chaque commission avec propriété photo
- [ ] Indicateur de statut (En attente/Payée/Annulée)
- [ ] PopupMenuButton pour filtrer

---

## 📝 ÉTAPE 2: Créer Agent Territories Screen
- [ ] Créer `lib/features/agent/screens/agent_territories_screen.dart`
- [ ] Liste des zones géographiques assignées
- [ ] Bouton "+" pour ajouter nouvelle zone
- [ ] Dialog/formulaire ajout territoire (ville, région, quartier)
- [ ] Validation des champs
- [ ] Swipe pour supprimer (optional)

---

## 📝 ÉTAPE 3: Créer Agent Performance Screen
- [ ] Créer `lib/features/agent/screens/agent_performance_screen.dart`
- [ ] Stats cards: propriétés, validées, en attente, vues, conversions
- [ ] Graphique évolution mensuelle (使用 fl_chart ou simple List)
- [ ] Sélecteur de période (semaine/mois/trimestre/année)
- [ ] Top propriétés les plus vues
- [ ] Tendance des gains

---

## 📝 ÉTAPE 4: Améliorer Agent Dashboard
- [ ] Ajouter "Vues propriétés" aux stats
- [ ] Ajouter "Total commissions" aux stats  
- [ ] Ajouter "Zone géographique" aux stats
- [ ] Ajouter bouton "Mes Commissions" dans Actions Rapides
- [ ] Ajouter bouton "Mes Territoire" dans Actions Rapides
- [ ] Ajouter bouton "Mes Performances" dans Actions Rapides

---

## 📝 ÉTAPE 5: Améliorer Create Property Screen (Stepper)
- [ ] Réorganiser en étapes avec Stepper (7 étapes)
- [ ] Étape 1: Catalogue et Type (Résidentiel/Commercial/Projet)
- [ ] Étape 2: Informations générales (Titre, Prix, Description)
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

## 📝 ÉTAPE 6: Mettre à jour les Routes
- [ ] Ajouter routes dans main.dart pour:
  - `/agent/commissions`
  - `/agent/territories`
  - `/agent/performance`

---

## 📋 Ordre de Priorité

1. **CRITIQUE** - Agent Commissions Screen
2. **CRITIQUE** - Dashboard Agent enrichi + navigation
3. **HAUTE** - Agent Territories Screen
4. **HAUTE** - Agent Performance Screen
5. **MOYENNE** - Formulaire Caractéristiques (Score ORIZON)

---

## 📁 Fichiers à créer:
- `lib/features/agent/screens/agent_commissions_screen.dart`
- `lib/features/agent/screens/agent_territories_screen.dart`
- `lib/features/agent/screens/agent_performance_screen.dart`

## 📁 Fichiers à modifier:
- `lib/features/agent/screens/agent_dashboard_screen.dart`
- `lib/features/property/screens/create_property_screen.dart`
- `lib/main.dart` (routes)

---

## 🎨 Structure UI

### Agent Commissions Screen:
```
┌─────────────────────────────────┐
│  Mes Commissions          🔄    │
├─────────────────────────────────┤
│  ┌───────────────────────────┐  │
│  │ Résumé financier          │  │
│  │ Total: XFCFA  │ En att: Y │  │
│  │ Payé: ZFCFA   │ Total: N  │  │
│  └───────────────────────────┘  │
│                                  │
│  Filtre: [Tous ▼]                │
│                                  │
│  ┌───────────────────────────┐  │
│  │ 💰 Commission #123        │  │
│  │ Appartement Lomé          │  │
│  │ 50,000 XOF │ ⏳ En attente │  │
│  └───────────────────────────┘  │
│                                  │
└─────────────────────────────────┘
```

### Agent Territories Screen:
```
┌─────────────────────────────────┐
│  Mes Territoires          +     │
├─────────────────────────────────┤
│  ┌───────────────────────────┐  │
│  │ 📍 Centre Ville           │  │
│  │ Lomé, Maritime            │  │
│  │ 5 propriétés              │  │
│  └───────────────────────────┘  │
│                                  │
│  ┌───────────────────────────┐  │
│  │ 📍 Bè Head                │  │
│  │ Lomé, Maritime            │  │
│  │ 3 propriétés              │  │
│  └───────────────────────────┘  │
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

