# TODO - Implémentation Complète des Nouvelles Fonctionnalités

## Tâches terminées
- [ ] PHASE 4: Système de notation automatique (étoiles)
- [ ] PHASE 1: Admin peut créer propriétés + pas de validation
- [ ] PHASE 2: Système de chat (Client ↔ Agent ↔ Admin oversight)
- [ ] PHASE 3: Agent peut enregistrer propriétaires

---

## PHASE 4: Notation Automatique (Étoiles)
### Modèles
- [ ] 4.1 Ajouter `calculateStarRating()` dans PropertyService

### Services
- [ ] 4.2 Implémenter `calculateStarRating()` avec logique de scoring
- [ ] 4.3 Intégrer dans la création de propriété

### Tests
- [ ] 4.4 Vérifier le calcul des étoiles selon les équipements

---

## PHASE 1: Admin & Pas de Validation
### Services Backend (Frontend mocks)
- [ ] 1.1 Ajouter `createProperty()` dans AdminService
- [ ] 1.2 Ajouter `getAllProperties()` simplifié (sans filtrage validated)
- [ ] 1.3 Ajouter `deleteProperty()` pour admin

### Providers
- [ ] 1.4 Mettre à jour `AdminProvider` avec `createProperty`
- [ ] 1.5 Retirer le filtrage "pending" des propriétés

### Écrans Admin
- [ ] 1.6 Ajouter bouton "Ajouter propriété" dans AdminPropertiesScreen
- [ ] 1.7 Créer/rediriger vers CreatePropertyScreen avec mode admin
- [ ] 1.8 Mettre à jour AdminAllPropertiesScreen (pas de filtrage validated)
- [ ] 1.9 Conserver AdminValidationsScreen pour agents/propriétaires seulement

### Écrans Utilisateurs
- [ ] 1.10 HomeScreen: Afficher toutes les propriétés (pas только validées)
- [ ] 1.11 PropertyProvider: Retirer le filtrage par status

---

## PHASE 2: Système de Chat
### Nouveaux Modèles
- [ ] 2.1 Créer `lib/core/models/conversation.dart`
- [ ] 2.2 Créer `lib/core/models/chat_message.dart`

### Services
- [ ] 2.3 Créer `lib/core/services/chat_service.dart`
  - [ ] `createConversation(propertyId, clientId)`
  - [ ] `getConversations(userId, userType)`
  - [ ] `getMessages(conversationId)`
  - [ ] `sendMessage(conversationId, message)`
  - [ ] `markAsRead(messageId)`
  - [ ] `getConversationsForAdmin()` (pour oversight)

### Providers
- [ ] 2.4 Créer `lib/core/providers/chat_provider.dart`
  - [ ] Listes des conversations
  - [ ] Messages d'une conversation
  - [ ] Envoi de messages
  - [ ] Notifications de nouveaux messages

### Écrans Chat
- [ ] 2.5 Créer `lib/features/chat/screens/chat_list_screen.dart`
  - [ ] Liste des conversations (Client/Agent/Admin)
  - [ ] Indicateur de messages non lus

- [ ] 2.6 Créer `lib/features/chat/screens/chat_detail_screen.dart`
  - [ ] Interface de chat avec liste de messages
  - [ ] Champ de saisie
  - [ ] Boutons快速: "Demander visite", "Confirmer bien"
  - [ ] Info conversation (propriété, interlocuteur)

- [ ] 2.7 Créer `lib/features/chat/screens/property_chat_screen.dart`
  - [ ] Chat contextuel depuis une propriété
  - [ ] Bouton "Contacter l'agent"

### Intégration PropertyDetails
- [ ] 2.8 Ajouter bouton "Chat" dans PropertyDetailsScreen
- [ ] 2.9 Rediriger vers PropertyChatScreen ou ChatDetailScreen

### Navigation
- [ ] 2.10 Ajouter onglet "Messages" dans bottom navigation
  - [ ] Pour client: conversations actives
  - [ ] Pour agent: conversations avec clients
  - [ ] Pour admin: toutes les conversations (lecture seule)

---

## PHASE 3: Agent - Enregistrement Propriétaires
### Nouveaux Modèles
- [ ] 3.1 Créer `lib/core/models/owner_registration.dart`

### Services
- [ ] 3.2 Créer `lib/core/services/owner_service.dart` (ou étendre AgentService)
  - [ ] `checkExistingOwner(phone, email)`
  - [ ] `registerOwner(data)` - pour agents
  - [ ] `getRegisteredOwners(agentId)`

### Providers
- [ ] 3.3 Mettre à jour `AgentProvider`
  - [ ] `checkExistingOwner()`
  - [ ] `registerOwner()`
  - [ ] `getRegisteredOwners()`

### Écrans Agent
- [ ] 3.4 Créer `lib/features/agent/screens/register_owner_screen.dart`
  - [ ] Formulaire: Nom, Prénom, Téléphone, Email, Adresse, Ville, Région
  - [ ] Vérification automatique si propriétaire existe
  - [ ] Affichage du résultat de vérification

- [ ] 3.5 Créer `lib/features/agent/screens/agent_owners_screen.dart`
  - [ ] Liste des propriétaires enregistrés par l'agent
  - [ ] Bouton "Ajouter propriétaire"

- [ ] 3.6 Intégrer dans AgentDashboardScreen
  - [ ] Section "Propriétaires enregistrés"
  - [ ] Bouton d'accès rapide

### Intégration CreatePropertyScreen
- [ ] 3.7 Modifier `CreatePropertyScreen` pour agents
  - [ ] Bouton "Sélectionner/Saisir propriétaire"
  - [ ] Si propriétaire existant: auto-attribution
  - [ ] Si nouveau: formulaire d'enregistrement
  - [ ] Liaison automatique propriété-propriétaire

---

## Notes d'Implémentation

### Priorité d'implémentation
1. PHASE 4 (Étoiles) - Plus simple, pas de nouveaux écrans
2. PHASE 1 (Admin/Sans validation) - Modifications mineures
3. PHASE 3 (Agent Owner) - Nouveau formulaire
4. PHASE 2 (Chat) - Le plus complexe

### Considérations Backend
Ces modifications frontend nécessitent des endpoints backend :
- `POST /admin/properties`
- `POST /conversations`
- `POST /messages`
- `GET /conversations`
- `GET /conversations/admin`
- `POST /agent/owners/register`
- `GET /agent/owners/check`

### Tests Manuels
Après implémentation, tester :
1. Création propriété admin → Affichage immédiat
2. Calcul automatique des étoiles selon équipements
3. Enregistrement propriétaire existant → Attribution auto
4. Chat client → Agent → Réponse
5. Admin voit toutes les conversations

---

## Fichiers à créer
```
lib/core/models/
  conversation.dart
  chat_message.dart
  owner_registration.dart

lib/core/services/
  chat_service.dart

lib/core/providers/
  chat_provider.dart

lib/features/chat/
  screens/
    chat_list_screen.dart
    chat_detail_screen.dart
    property_chat_screen.dart

lib/features/agent/
  screens/
    register_owner_screen.dart
    agent_owners_screen.dart
```

## Fichiers à modifier
```
lib/core/services/property_service.dart
lib/core/services/admin_service.dart
lib/core/providers/admin_provider.dart
lib/core/providers/agent_provider.dart
lib/features/admin/screens/admin_properties_screen.dart
lib/features/admin/screens/admin_all_properties_screen.dart
lib/features/home/screens/home_screen.dart
lib/features/property_details/screens/property_details_screen.dart
lib/features/agent/screens/agent_dashboard_screen.dart
lib/features/property/screens/create_property_screen.dart
lib/main.dart
```

