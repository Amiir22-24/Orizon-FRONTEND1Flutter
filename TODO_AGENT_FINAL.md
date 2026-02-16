# TODO - Complétion Section Agent ORIZON

## Objectif
Compléter la section Agent pour atteindre 100% des spécifications

---

## 🚀 TÂCHES À FAIRE

### 📝 ÉTAPE 1: Ajouter Routes Agent dans main.dart
- [ ] Ajouter `/agent/dashboard`
- [ ] Ajouter `/agent/commissions`
- [ ] Ajouter `/agent/territories`
- [ ] Ajouter `/agent/performance`
- [ ] Ajouter `/agent/properties`

### 📝 ÉTAPE 2: Créer CreatePropertyStepperScreen avec Étape 3 Caractéristiques
- [ ] Créer `lib/features/property/screens/create_property_stepper_screen.dart`
- [ ] **Étape 1: Catalogue et Type** (existant)
- [ ] **Étape 2: Informations générales** (existant)
- [ ] **Étape 3: CARACTÉRISTIQUES DÉTAILLÉES (NOUVEAU)**
  - Construction: Murs, Toit, Fenêtres, Sol
  - Services: Eau, Électricité, Climatisation
  - Sécurité: Type sécurité, Clôture
  - Localisation: Quartier, Valeur marché
  - **Afficher Score ORIZON en temps réel (étoiles prédites)**
- [ ] **Étape 4: Équipements** (existant)
- [ ] **Étape 5: Localisation** (existant)
- [ ] **Étape 6: Photos** (existant)
- [ ] **Étape 7: Prévisualisation** (nouveau)

---

## 📊 Progression

```
Étape 1: [ ] Routes main.dart (0%)
Étape 2: [ ] Stepper Caractéristiques (0%)

Total: 0% → 15% → 100%
```

---

## 📁 Fichiers à modifier

### 1. lib/main.dart
```dart
'/agent/dashboard': (context) => const AgentDashboardScreen(),
'/agent/commissions': (context) => const AgentCommissionsScreen(),
'/agent/territories': (context) => const AgentTerritoriesScreen(),
'/agent/performance': (context) => const AgentPerformanceScreen(),
'/agent/properties': (context) => const AgentPropertiesScreen(),
```

### 2. lib/features/property/screens/create_property_stepper_screen.dart
- Créer nouveau fichier avec structure Stepper
- Intégrer étape 3 Caractéristiques détaillées
- Afficher Score ORIZON temps réel

---

## 📋 Ordre de Priorité

1. **CRITIQUE** - Routes main.dart
2. **CRITIQUE** - CreatePropertyStepperScreen avec Score ORIZON

---

## 🔗 Dépendances

- `intl` pour les dates (déjà utilisé)
- `provider` (déjà utilisé)
- `agent_service.dart` - calculatePropertyScore() (déjà implémenté)

