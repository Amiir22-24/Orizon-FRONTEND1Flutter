# Plan Complet - Chat, Occupancy et Tableaux de Bord

## 1. MODIFICATIONS DE LA VALIDATION DES PROPRIÉTÉS

### 1.1 Supprimer la validation avant affichage
- Les propriétés créées par Agent, Propriétaire ou Admin s'affichent immédiatement pour tous les utilisateurs
- Modifier `property_service.dart` - méthode `getAllProperties()`
- Modifier `property_provider.dart` - supprimer validation avant retour

### 1.2 Bouton "Consulter" sur chaque propriété
- Ajouter un bouton "Consulter" sur chaque carte de propriété (`property_card.dart`)
- Ce bouton ouvre le chatbot avec le créateur de la propriété

---

## 2. SYSTÈME DE CHATBOT

### 2.1 Chatbot avec le créateur de la propriété
- Bouton "Consulter" → ouvre `chat_detail_screen.dart` avec le créateur
- Créateur peut être : Admin, Agent, ou Propriétaire
- Les discussions sont persistantes (historique sauvegardé)

### 2.2 Admin peut suivre toutes les conversations
- Ajouter une page `admin_all_conversations_screen.dart`
- Liste de toutes les conversations
- Accès en lecture seule à chaque conversation

### 2.3 Admin notifié pour chaque message
- Service de notification
- Quand un message est envoyé, notifier l'admin
- Afficher notification dans `notifications_screen.dart`

### 2.4 Chat personnel Admin-Client
- Chaque client a un chatbot personnel avec l'admin
- Accessible depuis le tableau de bord client

---

## 3. OCCUPATION DES PROPRIÉTÉS

### 3.1 Bouton "Occupé" sur chaque propriété
- Afficher bouton "Occupé" sur chaque propriété
- Visible pour l'admin, le propriétaire, et l'agent qui a créé la propriété

### 3.2 Processus d'occupation
1. Cliquer sur "Occupé"
2. Afficher écran de sélection de client
3. Créer/enregistrer le contrat d'occupation
4. Marquer la propriété comme "occupée"
5. Masquer la propriété aux autres utilisateurs

### 3.3 Fichiers à créer/modifier
- `lib/features/property/screens/occupancy_screen.dart` (NOUVEAU)
- `lib/features/property/screens/contract_screen.dart` (NOUVEAU)
- `lib/core/models/occupancy_contract.dart` (NOUVEAU)
- `lib/core/services/occupancy_service.dart` (NOUVEAU)

---

## 4. TABLEAU DE BORD CLIENT

### 4.1 Structure du Dashboard Client
```
Dashboard Client:
├── Section 1: Propriétés Disponibles (avant occupation)
│   ├── Liste des propriétés disponibles
│   ├── Bouton "Consulter" → Chatbot avec créateur
│   └── Bouton "Occupé" (si applicable)
│
├── Section 2: Ma Propriété Occupée (après occupation)
│   ├── Onglet 1: Paiements (Fedapay, Tmoney, Flooz)
│   │   ├── Effectuer paiement
│   │   ├── Historique
│   │   └── Suivi des paiements
│   │
│   ├── Onglet 2: Reçus
│   │   ├── Liste des reçus
│   │   ├── Téléchargement PDF
│   │   └── Preuve de paiement
│   │
│   ├── Onglet 3: Chat avec Admin
│   │   ├── Chatbot personnel avec admin
│   │   └── Historique des messages
│   │
│   ├── Onglet 4: Chat avec Propriétaire
│   │   ├── Conversation avec propriétaire
│   │   └── Messages après occupation
│   │
│   └── Onglet 5: Chat avec Agent
│       ├── Conversation avec agent
│       └── Messages avant occupation uniquement
```

### 4.2 Fichiers à créer
- `lib/features/client/screens/client_dashboard_screen.dart` (NOUVEAU)
- `lib/features/client/screens/client_occupied_property_screen.dart` (NOUVEAU)
- `lib/features/client/screens/client_payments_screen.dart` (NOUVEAU)
- `lib/features/client/screens/client_receipts_screen.dart` (NOUVEAU)
- `lib/features/client/screens/client_chat_admin_screen.dart` (NOUVEAU)

---

## 5. TABLEAU DE BORD PROPRIÉTAIRE

### 5.1 Structure du Dashboard Propriétaire
```
Dashboard Propriétaire:
├── Section 1: Mes Propriétés
│   ├── Propriétés créées par moi
│   ├── Propriétés créées par mes agents
│   └── Statut de chaque propriété
│
├── Section 2: Transactions
│   ├── Vérification des transactions vers mon compte
│   ├── Identifiants du client qui a payé
│   ├── Historique des paiements reçus
│   └── Notifications Tmoney/Flooz
│
├── Section 3: Mes Agents
│   ├── Liste des agents
│   ├── Propriétés postées par chaque agent
│   └── Performance des agents
│
├── Section 4: Mes Clients/Occupants
│   ├── Liste des utilisateurs qui ont occupé mes propriétés
│   ├── Propriété occupée
│   └── Date d'occupation
│
└── Section 5: Chatbots
    ├── Chat avec chaque client
    ├── Chat avec mes agents
    └── Chat avec l'admin
```

### 5.2 Fichiers à créer/modifier
- `lib/features/owner/screens/owner_dashboard_screen.dart` (MODIFIER)
- `lib/features/owner/screens/owner_transactions_screen.dart` (NOUVEAU)
- `lib/features/owner/screens/owner_agents_screen.dart` (NOUVEAU)
- `lib/features/owner/screens/owner_occupants_screen.dart` (NOUVEAU)

---

## 6. TABLEAU DE BORD ADMIN

### 6.1 Nouvelles fonctionnalités admin
- Page de suivi de toutes les conversations
- Notifications pour chaque message dans un chatbot
- Accès à tous les chats en lecture seule

### 6.2 Fichiers à créer
- `lib/features/admin/screens/admin_all_conversations_screen.dart` (NOUVEAU)

---

## 7. MODIFICATIONS DU MODÈLE DE DONNÉES

### 7.1 OccupancyContract (NOUVEAU)
```dart
class OccupancyContract {
  int id;
  int propertyId;
  int clientId;
  int ownerId;
  int? agentId;
  DateTime startDate;
  DateTime endDate;
  String contractUrl;
  String status;
  double amount;
  String paymentMethod;
}
```

### 7.2 Modifications Property
- Ajouter `isOccupied` (bool)
- Ajouter `occupiedByUserId` (int?)
- Ajouter `contractId` (int?)

---

## 8. PRIORITÉ D'IMPLÉMENTATION

### Phase 1: Modifications de base
1. Supprimer validation avant affichage propriétés
2. Ajouter bouton "Consulter" sur propriété
3. Ajouter bouton "Occupé" sur propriété

### Phase 2: Chatbot avec créateur propriété
4. Modifier chat_detail_screen.dart pour supporter multi-conversations
5. Créer logique de chatbot avec Admin/Agent/Propriétaire

### Phase 3: Admin - Suivi conversations
6. Créer admin_all_conversations_screen.dart
7. Ajouter système de notification admin

### Phase 4: Occupation propriété
8. Créer occupancy_screen.dart
9. Créer contract_screen.dart
10. Créer occupancy_service.dart

### Phase 5: Tableau de bord Client
11. Créer client_dashboard_screen.dart
12. Créer client_payments_screen.dart
13. Créer client_receipts_screen.dart

### Phase 6: Tableau de bord Propriétaire
14. Modifier owner_dashboard_screen.dart
15. Créer owner_transactions_screen.dart
16. Créer owner_agents_screen.dart

---

## 9. COULEURS ET STYLE
- Principal: Color(0xFF1E88E5) (Bleu)
- Success: Color(0xFF4CAF50)
- Warning: Color(0xFFFF9800)
- Danger: Color(0xFFF44336)
- Chat Admin: Color(0xFF9C27B0)
- Chat Propriétaire: Color(0xFF2196F3)
- Chat Agent: Color(0xFF009688)

