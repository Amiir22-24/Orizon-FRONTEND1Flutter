# Plan de Correction - Section Client

## Résumé des Modifications Requises

### Objectif
Corriger et compléter la section client selon le cahier des charges:
- Bouton discussion sur chaque propriété
- Section favoris dédiée client
- Accès aux 3 chatbots après validation occupation
- Filtres par structures/équipements

---

## Fichiers à Créer

### 1. `lib/features/client/screens/client_favorites_screen.dart`
- Écran dédié aux favoris du client
- Filtre: uniquement propriétés non occupées
- Bouton discussion avec agent
- Bouton supprimer favori

### 2. `lib/features/client/screens/client_chat_list_screen.dart`
- Conversations avec agents (nom agent + détails propriété)
- Conversations avec propriétaire (après occupation validée)
- Conversations avec admin
- Indicateurs visuels clairs

---

## Fichiers à Modifier

### 1. `lib/features/client/screens/client_dashboard_screen.dart`
- Navigation vers: Propriétés, Favoris, Transactions, Notifications, Aide
- Bouton "Mettre en favori" sur chaque propriété
- Bouton "Discuter" sur chaque propriété

### 2. `lib/features/property_details/screens/property_details_screen.dart`
- Bouton "Discuter avec l'agent" prominent
- Badge agent avec nom et photo
- Expérience de discussion fluide

### 3. `lib/features/client/screens/client_occupancy_detail_screen.dart` (NOUVEAU)
- Après validation occupation
- Accès rapide: Chat Agent | Chat Propriétaire | Chat Admin
- Actions: Effectuer paiement | Voir contrat | Reçus

### 4. `lib/features/chat/screens/chat_detail_screen.dart`
- Afficher le nom de l'agent et le titre de la propriété
- Info-bulle de l'agent avec photo, nom, note

---

## Plan d'Implémentation

### Phase 1: Favoris Client
- [ ] Créer client_favorites_screen.dart
- [ ] Intégrer avec favorite_provider
- [ ] Ajouter boutons discussion/voir détails

### Phase 2: Bouton Discussion Propriété
- [ ] Modifier property_details_screen.dart
- [ ] Ajouter FloatingActionButton "Discuter"
- [ ] Intégrer avec chat_service pour créer conversation

### Phase 3: Accès Post-Occupation
- [ ] Créer client_occupancy_detail_screen.dart
- [ ] 3 boutons: Agent | Propriétaire | Admin
- [ ] Navigation vers les conversations respectives

### Phase 4: Chat List Amélioré
- [ ] Modifier chat_list_screen.dart
- [ ] Afficher nom agent + titre propriété
- [ ] Icônes colorées par type (agent/propriétaire/admin)

---

## Détails Techniques

### Conversation Model
```dart
class Conversation {
  final int id;
  final int propertyId;
  final String propertyTitle;
  final int? agentId;
  final String agentName;
  final String agentPhoto;
  final int? ownerId;
  final String ownerName;
  final int? adminId;
  final String lastMessage;
  final DateTime lastMessageAt;
}
```

### Navigation Client Dashboard
```dart
// Navigation drawer ou bottom bar
drawer: ClientDrawer(),
bottomNavigationBar: ClientBottomNavBar()

// Items:
- Accueil (Propriétés)
- Favoris
- Transactions
- Aide
```

### Chat Button on Property Card
```dart
ElevatedButton.icon(
  onPressed: () => _startChat(property),
  icon: Icons.chat,
  label: Text('Discuter avec ${property.agentName}'),
)
```

---

## Ordre de Priorité

1. **P0 - Critique:**
   - Bouton discussion sur propriété
   - Accès post-occupation aux 3 chatbots
   
2. **P1 - Important:**
   - Écran favoris dédié client
   - Filtres par équipements
   
3. **P2 - Complémentaire:**
   - Chat list amélioré
   - Design UI raffiné

