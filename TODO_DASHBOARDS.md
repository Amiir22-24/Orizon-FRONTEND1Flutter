# Plan d'implémentation - Tableaux de Bord Client et Agent

## 1. Tableau de Bord Client (User Dashboard)

### 1.1 Structure du Dashboard
```
Dashboard Client:
├── Section 1: Propriétés Disponibles
│   ├── Grid/List des propriétés disponibles
│   ├── Filtres par ville, prix, type
│   └── Bouton "Consulter" pour chaque propriété
│
└── Section 2: Ma Propriété Occupée (si applicable)
    ├── Informations de la propriété occupée
    ├── Onglet 1: Paiements (Fedapay, Tmoney, Flooz)
    │   ├── Historique des paiements
    │   ├── Effectuer un nouveau paiement
    │   └── Preuves de paiement (reçus)
    │
    ├── Onglet 2: Chat avec l'Agent
    │   ├── Conversation directe avec l'agent
    │   ├── Historique des messages
    │   └── Notifications de nouveaux messages
    │
    ├── Onglet 3: Chat avec le Propriétaire
    │   ├── Conversation directe avec le propriétaire
    │   ├── Historique des messages
    │   └── Notifications de nouveaux messages
    │
    └── Onglet 4: Mes Reçus
        ├── Liste de tous les reçus
        ├── Téléchargement PDF
        ├── Détails de chaque transaction
        └── Filtre par période
```

### 1.2 Fichiers à créer/modifier
- `lib/features/user/screens/user_dashboard_screen.dart` (NOUVEAU)
- `lib/features/user/screens/user_occupied_property_screen.dart` (NOUVEAU)
- `lib/features/user/screens/user_payments_screen.dart` (NOUVEAU)
- `lib/features/user/screens/user_receipts_screen.dart` (NOUVEAU)
- `lib/features/chat/screens/chat_detail_screen.dart` (MODIFIER)
- `lib/core/providers/payment_provider.dart` (MODIFIER)
- `lib/core/services/payment_service.dart` (MODIFIER)

---

## 2. Tableau de Bord Agent (Agent Dashboard)

### 2.1 Modification de la création de propriété
```
Create Property Screen:
├── Ajout obligatoire du champ "Propriétaire"
│   ├── Recherche de propriétaire existant
│   ├── Créer un nouveau propriétaire
│   └── Validation: Impossible de créer sans propriétaire
└── Liste déroulante des propriétaires disponibles
```

### 2.2 Nouvelles sections pour l'Agent
```
Dashboard Agent:
├── Section 1: Mes Propriétés avec Propriétaires
│   ├── Liste des propriétés créées
│   ├── Affichage du propriétaire assigné
│   ├── Modifier le propriétaire
│   └── Statut de chaque propriété
│
├── Section 2: Clients/Occupants de Mes Propriétés
│   ├── Liste des clients par propriété
│   ├── Informations du client
│   ├── Propriété occupée
│   └── Date d'occupation
│
├── Section 3: Mes Conversations (Chatbots)
│   ├── Liste des conversations actives
│   ├── Chatbot individuel par client
│   ├── Historique des messages
│   └── Notifications de nouveaux messages
│
└── Section 4: Propriétés Occupées
    ├── Liste des propriétés occupées
    ├── Client occupant
    └── Date d'occupation
```

### 2.3 Fichiers à créer/modifier
- `lib/features/agent/screens/agent_dashboard_screen.dart` (MODIFIER)
- `lib/features/agent/screens/agent_properties_with_owners_screen.dart` (NOUVEAU)
- `lib/features/agent/screens/agent_occupants_screen.dart` (NOUVEAU)
- `lib/features/agent/screens/agent_occupied_properties_screen.dart` (NOUVEAU)
- `lib/features/agent/screens/create_property_screen.dart` (MODIFIER - ajout propriétaire obligatoire)
- `lib/features/property/screens/create_property_screen.dart` (MODIFIER)
- `lib/core/services/agent_service.dart` (MODIFIER)
- `lib/core/providers/agent_provider.dart` (MODIFIER)

---

## 3. Modifications de l'API/Service

### 3.1 Nouvelles méthodes dans PropertyService
```dart
// Pour Agent - Propriétés avec propriétaires
Future<List<Property>> getAgentPropertiesWithOwners(int agentId);

// Pour Agent - Propriétés occupées
Future<List<Property>> getAgentOccupiedProperties(int agentId);

// Pour Agent - Occupants des propriétés
Future<List<Occupant>> getPropertyOccupants(int agentId);
```

### 3.2 Nouvelles méthodes dans PaymentService
```dart
// Pour Client - Historique des paiements
Future<List<Payment>> getUserPayments(int userId);

// Pour Client - Génération de reçu
Future<String> generateReceipt(int paymentId);

// Pour Client - Liste des reçus
Future<List<Receipt>> getUserReceipts(int userId);
```

---

## 4. Priorité d'implémentation

### Phase 1: Agent Dashboard (Haute priorité)
1. Modifier CreatePropertyScreen pour propriétaire obligatoire
2. Créer AgentPropertiesWithOwnersScreen
3. Créer AgentOccupiedPropertiesScreen
4. Créer AgentOccupantsScreen
5. Modifier AgentDashboardScreen avec nouvelles sections

### Phase 2: Client Dashboard (Haute priorité)
1. Créer UserDashboardScreen
2. Créer UserOccupiedPropertyScreen
3. Créer UserPaymentsScreen
4. Créer UserReceiptsScreen

### Phase 3: Chat Integration (Moyenne priorité)
1. Modifier ChatDetailScreen pour supporter agent/propriétaire
2. Créer service de notification pour chat

---

## 5. Couleur et Style
- Conserver la couleur principale: Color(0xFF1E88E5) (Bleu)
- Vert pour paiements: Color(0xFF4CAF50)
- Orange pour notifications: Color(0xFFFF9800)
- Rouge pour propriétés occupées: Color(0xFFF44336)

