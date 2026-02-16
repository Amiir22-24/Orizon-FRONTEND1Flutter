# 📋 Plan d'Implémentation - Section Agent ORIZON

## Objectif
Compléter la section Agent pour respecter les spécifications du document "# Fonctionnalités des Sections - Frontend Flutter ORIZON"

---

## 📝 PHASE 1: Nouveaux Écrans Agent

### 1.1 Agent Commissions Screen
- [ ] Créer `lib/features/agent/screens/agent_commissions_screen.dart`
- [ ] Tableau des commissions avec filtre par statut
- [ ] Afficher: Total gains, En attente, Payé
- [ ] Carte de résumé financier
- [ ] Navigation depuis le Dashboard

### 1.2 Agent Territories Screen  
- [ ] Créer `lib/features/agent/screens/agent_territories_screen.dart`
- [ ] Liste des zones géographiques assignées
- [ ] Bouton ajouter nouvelle zone
- [ ] Formulaire ajout/modification zone
- [ ] Validation et feedback

### 1.3 Agent Performance Screen
- [ ] Créer `lib/features/agent/screens/agent_performance_screen.dart`
- [ ] Graphique évolution mensuelle
- [ ] Stats: propriétés vues, propriétés validées, taux conversion
- [ ] Période de filtre (mois, trimestre, année)

---

## 📝 PHASE 2: Amélioration Dashboard Agent

### 2.1 Statistiques Complémentaires
- [ ] Ajouter "Vues propriétés" au dashboard
- [ ] Ajouter "Total commissions" au dashboard
- [ ] Ajouter "Zone géographique" au dashboard
- [ ] Mise à jour `agent_dashboard_screen.dart`

### 2.2 Navigation vers Nouveaux Écrans
- [ ] Ajouter bouton "Mes Commissions" dans Actions Rapides
- [ ] Ajouter bouton "Mes Territoire" dans Actions Rapides  
- [ ] Ajouter bouton "Mes Performances" dans Actions Rapides

---

## 📝 PHASE 3: Formulaire Propriété - Caractéristiques Détaillées

### 3.1 Mise à jour CreatePropertyScreen
- [ ] Réorganiser en étapes avec Stepper (7 étapes)
- [ ] Étape 1: Catalogue et Type (existant)
- [ ] Étape 2: Infos générales (existant)
- [ ] **Étape 3: CARACTÉRISTIQUES DÉTAILLÉES (NOUVEAU)**
  - [ ] Construction: Murs, Toit, Fenêtres, Sol
  - [ ] Services: Eau, Électricité, Climatisation
  - [ ] Sécurité: Type sécurité, Clôture
  - [ ] Localisation: Quartier, Valeur marché, Risque inondation

### 3.2 Intégration Score ORIZON
- [ ] Connecter les champs au calcul de score
- [ ] Afficher score en temps réel
- [ ] Afficher étoiles prédites
- [ ] Étapes 4-7 existantes (Équipements, Localisation, Photos, Aperçu)

---

## 📝 PHASE 4: Mise à jour Provider et Service

### 4.1 Agent Provider
- [ ] Ajouter `fetchCommissions({String? status, int page})`
- [ ] Ajouter `fetchTerritories()`
- [ ] Ajouter `addTerritory(Map<String, dynamic> data)`
- [ ] Ajouter `deleteTerritory(int id)`
- [ ] Ajouter `fetchPerformance({String? period})`

### 4.2 Agent Service (déjà implémenté)
- [ ] Vérifier que toutes les méthodes API sont appelées correctement
- [ ] Ajouter gestion des erreurs détaillée

---

## 📝 PHASE 5: Modèles de Données ✅ COMPLÉTÉ

### 5.1 Créer Commission Model
- [x] Créer `lib/core/models/commission.dart`

### 5.2 Créer Territory Model  
- [x] Créer `lib/core/models/territory.dart`

### 5.3 Créer Performance Model
- [x] Créer `lib/core/models/agent_performance.dart`

---

## 📝 PHASE 6: Navigation

### 6.1 Mise à jour Navigation
- [ ] Ajouter routes dans main.dart
- [ ] Mettre à jour Drawer/BottomNavigation si nécessaire

---

## 📋 Ordre de Priorité

1. **CRITIQUE** - Formulaire Caractéristiques (Score ORIZON)
2. **HAUTE** - Agent Commissions Screen
3. **HAUTE** - Dashboard Agent enrichi
4. **MOYENNE** - Agent Territories Screen
5. **MOYENNE** - Agent Performance Screen

---

## 🔗 Références API

```
GET  /api/v1/agent/dashboard        → Dashboard
GET  /api/v1/agent/properties       → Liste propriétés
POST /api/v1/agent/properties       → Créer propriété
PUT  /api/v1/agent/properties/{id}  → Modifier propriété
GET  /api/v1/agent/commissions      → Liste commissions
GET  /api/v1/agent/territories      → Liste territoires
POST /api/v1/agent/territories      → Ajouter territoire
GET  /api/v1/agent/performance      → Rapport performance
```

---

## 📊 Structure Fichiers à Créer/Modifier

### Nouveaux fichiers:
- `lib/features/agent/screens/agent_commissions_screen.dart`
- `lib/features/agent/screens/agent_territories_screen.dart`
- `lib/features/agent/screens/agent_performance_screen.dart`
- `lib/core/models/commission.dart`
- `lib/core/models/territory.dart`
- `lib/core/models/agent_performance.dart`

### Fichiers à modifier:
- `lib/features/agent/screens/agent_dashboard_screen.dart`
- `lib/features/property/screens/create_property_screen.dart`
- `lib/core/providers/agent_provider.dart`
- `lib/main.dart` (routes)

