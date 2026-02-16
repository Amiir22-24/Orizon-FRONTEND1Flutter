# TODO: État des Lieux et Travail Restant - Application Orizon Immo

## ✅ PARTIES DÉJÀ IMPLÉMENTÉES

### Admin
- [x] `admin_users_screen.dart` - Gestion utilisateurs (Agents, Propriétaires, Clients)
- [x] `admin_user_detail_screen.dart` - Profil avec PDF rapport
- [x] `admin_activity_feed_screen.dart` - Flux d'activité complet
- [x] `admin_all_conversations_screen.dart` - Conversations Client-Agent/Propriétaire
- [x] `admin_dashboard_screen.dart` - Dashboard avec statistiques
- [x] `admin_transactions_screen.dart` - Transactions
- [x] `admin_contracts_screen.dart` - Contrats d'occupation
- [x] `admin_reports_screen.dart` - Rapports

### Agent
- [x] `agent_dashboard_screen.dart` - Dashboard agent
- [x] `agent_properties_screen.dart` - Liste propriétés
- [x] `agent_commissions_screen.dart` - Commissions
- [x] `agent_performance_screen.dart` - Performances
- [x] `agent_territories_screen.dart` - Territoires

### Propriétaire
- [x] `owner_dashboard_screen.dart` - Dashboard (basique)
- [x] `owner_properties_screen.dart` - Liste propriétés

### Client
- [x] `client_dashboard_screen.dart` - Dashboard client (basique)

---

## ❌ PARTIES NON ENCORE IMPLÉMENTÉES (À FAIRE)

### PHASE 1: ADMIN - AMÉLIORATIONS

#### 1.1 Admin - Propriétés triées + Section création admin
- [ ] Modifier `admin_all_properties_screen.dart` pour trier par date (plus récent)
- [ ] Ajouter section création propriété sur `admin_dashboard_screen.dart`

#### 1.2 Admin - Chat conversations avec recherche
- [ ] Améliorer `admin_all_conversations_screen.dart` avec barre de recherche
- [ ] Recherche par nom client/agent/propriétaire

#### 1.3 Admin - Statistics cards complètes
- [ ] 6 cartes sur dashboard admin:
  - [ ] Propriétés enregistrées
  - [ ] Propriétés non occupées
  - [ ] Agents actifs
  - [ ] Propriétaires
  - [ ] Propriétés occupées
  - [ ] Transactions effectuées

---

### PHASE 2: AGENT - AMÉLIORATIONS

#### 2.1 Agent - Propriétés Occupées vs Disponibles
- [ ] Modifier `agent_properties_screen.dart` pour avoir 2 onglets:
  - [ ] "Disponibles" (pas encore occupées)
  - [ ] "Occupées" (déjà louées)

#### 2.2 Agent - Chat list avec clients
- [ ] Créer `agent_chat_list_screen.dart` avec:
  - [ ] Grille de conversations
  - [ ] Header avec nom du client
  - [ ] Chaque carte = discussion avec 1 client

#### 2.3 Agent - Notifications
- [ ] Créer `agent_notifications_screen.dart` avec:
  - [ ] Message chat d'un client
  - [ ] Validation occupation propriété

---

### PHASE 3: PROPRIÉTAIRE - AMÉLIORATIONS

#### 3.1 Propriétaire - Propriétés Occupées vs Disponibles
- [ ] Modifier `owner_properties_screen.dart` pour avoir 2 onglets:
  - [ ] "Disponibles" (pas encore occupées)
  - [ ] "Occupées" (déjà louées)

#### 3.2 Propriétaire - Voir occupant + agent sur propriété occupée
- [ ] Sur propriété occupée, permettre de voir:
  - [ ] Profil de l'occupant
  - [ ] Agent qui a créé la propriété

#### 3.3 Propriétaire - Liste agents qui ont créé ses propriétés
- [ ] Créer `owner_agents_screen.dart` avec:
  - [ ] Liste des agents
  - [ ] Cliquer agent → voir ses propriétés

#### 3.4 Propriétaire - Liste occupants
- [ ] Créer `owner_occupants_screen.dart` avec:
  - [ ] Liste clients occupants
  - [ ] Cliquer occupant → voir propriété occupée

#### 3.5 Propriétaire - Transactions TMoney/Flooz
- [ ] Créer `owner_transactions_screen.dart` avec:
  - [ ] Transactions vers comptes TMoney/Flooz
  - [ ] Info client (identification)
  - [ ] Détails transaction

#### 3.6 Propriétaire - Chat list avec clients
- [ ] Créer `owner_chat_list_screen.dart` avec:
  - [ ] Grille de conversations
  - [ ] Header avec nom du client

#### 3.7 Propriétaire - Notifications
- [ ] Créer `owner_notifications_screen.dart` avec:
  - [ ] Message chat d'un client
  - [ ] Validation occupation propriété

---

### PHASE 4: CLIENT - AMÉLIORATIONS

#### 4.1 Client - Propriétés avec filtres
- [ ] Améliorer `client_dashboard_screen.dart` avec:
  - [ ] Filtres par commodités (WiFi, parking, etc.)
  - [ ] Recherche Google Maps (5-10km)
  - [ ] Bouton favoris sur chaque propriété

#### 4.2 Client - Section Favoris
- [ ] Améliorer `favorites_screen.dart`:
  - [ ] Supprimer automatiquement si propriété occupée
  - [ ] Notification quand propriété favorite occupée

#### 4.3 Client - Notifications
- [ ] Créer `client_notifications_screen.dart` avec:
  - [ ] Nouveau message chat
  - [ ] Occupation validée
  - [ ] Propriété favorite occupée
  - [ ] Transaction réussie vers propriétaire

#### 4.4 Client - Transactions + Reçus
- [ ] Créer `client_transactions_screen.dart` avec:
  - [ ] Formulaire TMoney/Flooz
  - [ ] Génération automatique reçu PDF
- [ ] Créer `client_receipts_screen.dart`:
  - [ ] Liste reçus (recent → ancien)

#### 4.5 Client - Chat list
- [ ] Créer `client_chat_list_screen.dart` avec:
  - [ ] Grille conversations (Agent + propriété)
  - [ ] Après occupation: Agent, Propriétaire, Admin

#### 4.6 Client - Aide/WhatsApp
- [ ] Créer `client_help_screen.dart` avec:
  - [ ] Chat direct avec Admin
  - [ ] Bouton WhatsApp

---

### PHASE 5: PROPRIÉTÉS - AMÉLIORATIONS

#### 5.1 Google Maps pour sélection localisation
- [ ] Modifier `create_property_screen.dart`:
  - [ ] Intégrer Google Maps place picker
  - [ ] Remplacer coordonnées manuelles
- [ ] Modifier `create_property_stepper_screen.dart`

#### 5.2 Matricule propriétaire sur propriété
- [ ] Afficher matricule sur fiche propriété
- [ ] Bouton voir profil propriétaire

#### 5.3 Notation automatique (étoiles)
- [ ] Créer `property_rating_calculator.dart`:
  - [ ] Calcul 1-5 étoiles selon commodités
  - [ ] Afficher étoiles sur cartes propriétés

#### 5.4 Galerie photos auto-scroll
- [ ] Améliorer `property_gallery.dart`:
  - [ ] Auto-scroll si >1 photo

#### 5.5 Recherche par localisation
- [ ] Améliorer `search_screen.dart`:
  - [ ] Recherche par nom lieu
  - [ ] Rayon proximité (5-10km)

---

### PHASE 6: INSCRIPTION

#### 6.1 Matricule auto-généré pour propriétaire
- [ ] Modifier `register_screen.dart`:
  - [ ] Auto-générer matricule PROP-YYYY-XXXXXX
  - [ ] Afficher sur profil propriétaire

---

### PHASE 7: CONTRATS & TRANSACTIONS

#### 7.1 Upload contrat occupation
- [ ] Améliorer `occupancy_screen.dart`:
  - [ ] Upload PDF contrat
  - [ ] Stocker URL contrat

#### 7.2 Génération automatique reçus
- [ ] Créer `receipt_generator.dart`:
  - [ ] Générer PDF après transaction
  - [ ] Inclure: ID, date, montant, méthode, infos

---

## ORDRE DE PRIORITÉ

### PRIORITÉ HAUTE
1. Agent: Propriétés Occupées vs Disponibles
2. Propriétaire: Transactions TMoney/Flooz avec client info
3. Propriétaire: Propriétés Occupées vs Disponibles
4. Client: Transactions + Reçus PDF
5. Client: Filtres propriétés (commodités, maps)

### PRIORITÉ MOYENNE
1. Agent: Chat list avec clients
2. Agent: Notifications
3. Propriétaire: Liste agents + occupants
4. Propriétaire: Chat list avec clients
5. Propriétaire: Notifications
6. Client: Chat list + Aide WhatsApp
7. Client: Notifications

### PRIORITÉ BASSE
1. Google Maps intégration
2. Notation automatique étoiles
3. Matricule auto-génération
4. Auto-scroll photos

---

## FICHIERS À CRÉER

```
lib/features/agent/screens/
  - agent_chat_list_screen.dart
  - agent_notifications_screen.dart

lib/features/owner/screens/
  - owner_agents_screen.dart
  - owner_occupants_screen.dart
  - owner_transactions_screen.dart
  - owner_transaction_detail_screen.dart
  - owner_chat_list_screen.dart
  - owner_notifications_screen.dart

lib/features/client/screens/
  - client_notifications_screen.dart
  - client_transactions_screen.dart
  - client_receipts_screen.dart
  - client_chat_list_screen.dart
  - client_help_screen.dart

lib/core/utils/
  - property_rating_calculator.dart
  - receipt_generator.dart
```

---

## FICHIERS À MODIFIER

```
lib/features/agent/screens/
  - agent_properties_screen.dart (onglets Occupées/Disponibles)

lib/features/owner/screens/
  - owner_properties_screen.dart (onglets Occupées/Disponibles)
  - owner_dashboard_screen.dart (sections complètes)

lib/features/client/screens/
  - client_dashboard_screen.dart (filtres, favoris)
  - favorites_screen.dart (auto-suppression)

lib/features/property/screens/
  - create_property_screen.dart (Google Maps, matricule)
  - create_property_stepper_screen.dart (Google Maps)
  - occupancy_screen.dart (upload PDF)

lib/features/property_details/screens/
  - property_details_screen.dart (bouton profil owner)

lib/main.dart (ajouter routes)
pubspec.yaml (dépendances)
```

---

*Document créé pour suivre l'avancement du projet Orizon Immo*
