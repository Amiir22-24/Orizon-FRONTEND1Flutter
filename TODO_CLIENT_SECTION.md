# Plan d'Implémentation - Section Client (Utilisateur)

## Résumé des Fonctionnalités Requises

### 1. Propriétés Disponibles
- [ ] Afficher toutes les propriétés non occupées (triées du plus récent au plus ancien)
- [ ] Filtres par structures/équipements disponibles
- [ ] Barre de recherche par nom de lieu ou localisation Google Maps (5-10km radius)
- [ ] Bouton de discussion sur chaque propriété pour chatter avec l'agent
- [ ] Système de notation étoilée (5 étoiles) basé sur les structures
- [ ] Galerie d'images avec défilement automatique si > 1 photo
- [ ] Bouton "Mettre en favori"

### 2. Favoris
- [ ] Section dédiée aux propriétés mises en favori
- [ ] Afficher uniquement les propriétés non encore occupées
- [ ] Accès rapide aux détails et discussion

### 3. Notifications Client
- [ ] Réception de messages chat
- [ ] Validation d'occupation de propriété
- [ ] Propriété favorite occupée par quelqu'un d'autre
- [ ] Transaction réussie vers le propriétaire

### 4. Transactions
- [ ] Effectuer paiements Flooz/Tmoney vers propriétaire
- [ ] Génération automatique des reçus après transaction
- [ ] Liste des reçus (du plus récent au plus ancien)
- [ ] Détails de chaque transaction

### 5. Chat Client
- [ ] Discussion avec agents (avec info propriété dans le header)
- [ ] Discussion avec propriétaire (après occupation validée)
- [ ] Discussion avec admin
- [ ] Bouton de redirection vers les différents chats après validation

### 6. Aide/Support
- [ ] Chat direct avec admin
- [ ] Bouton WhatsApp pour contact direct

---

## Fichiers à Créer/Modifier

### Nouveaux Fichiers à Créer:
1. `lib/features/client/screens/client_favorites_screen.dart` - Écran favoris
2. `lib/features/client/screens/client_help_screen.dart` - Écran aide (déjà existe, à compléter)
3. `lib/features/client/screens/client_transactions_screen.dart` - Écran transactions (déjà existe, à compléter)
4. `lib/features/client/screens/client_transaction_detail_screen.dart` - Détail transaction
5. `lib/features/client/screens/client_property_filter_screen.dart` - Filtres propriétés
6. `lib/core/providers/favorite_provider.dart` (à compléter)
7. `lib/core/services/favorite_service.dart` - Service favoris

### Fichiers à Modifier:
1. `lib/features/client/screens/client_dashboard_screen.dart` - Ajouter navigation
2. `lib/features/client/screens/client_receipts_screen.dart` - Déjà implémenté
3. `lib/core/providers/payment_provider.dart` - Ajouter fetchReceipts (fait)
4. `lib/core/models/property.dart` - Ajouter rating, features
5. `lib/features/property_details/screens/property_details_screen.dart` - Ajouter chat

---

## Plan d'Implémentation Détaillé

### Phase 1: Modèles et Services de Base
1. **Mettre à jour Property model:**
   - Ajouter `rating` (int)
   - Ajouter `features` (List<String>)
   - Ajouter `latitude`, `longitude` (pour GPS)

2. **Créer FavoriteService:**
   - `getFavorites(userId)`
   - `addFavorite(userId, propertyId)`
   - `removeFavorite(userId, propertyId)`

3. **Créer TransactionService:**
   - `createTransaction(data)`
   - `getTransactionsByUser(userId)`

### Phase 2: Écrans de Propriétés
1. **PropertyFilterScreen:**
   - Filtres par: chambre, cuisine, salle de bain,wifi, etc.
   - Recherche par lieu
   - Rayon de recherche (5-10km)

2. **Property Details avec Chat:**
   - Afficher détails complets
   - Galerie d'images auto-scroll
   - Rating display
   - Bouton "Discuter avec l'agent"

### Phase 3: Transactions et Reçus
1. **ClientTransactionsScreen:**
   - Liste des transactions
   - Bouton pour nouvelle transaction
   - Statut de chaque transaction

2. **TransactionFlow:**
   - Sélection méthode paiement (Flooz/Tmoney)
   - Entrée montant et numéro
   - Génération reçu automatique

### Phase 4: Chat et Notifications
1. **ClientChatListScreen:**
   - Conversations avec agents
   - Conversations avec propriétaires
   - Conversations avec admin

2. **ClientNotificationsScreen:**
   - Liste des notifications
   - Types: message, validation, occupation, transaction

### Phase 5: Help et Support
1. **ClientHelpScreen:**
   - Chat avec admin
   - Bouton WhatsApp

---

## Détails d'Implémentation

### Property Rating Calculator
```dart
// Calcul automatique des étoiles basé sur les équipements
int calculateRating(List<String> features) {
  int score = 0;
  
  //Salle de bain privée: +2
  //Cuisine équipée: +2  
  //WiFi: +1
  //Climatisation: +1
  //Parking: +1
  //Sécurité 24/7: +2
  //Piscine: +2
  //Machine à laver: +1
  
  if (score >= 9) return 5;
  if (score >= 7) return 4;
  if (score >= 5) return 3;
  if (score >= 3) return 2;
  return 1;
}
```

### Google Maps Location Search
```dart
// Recherche avec rayon de 5-10km
Future<List<Property>> searchByLocation({
  required double lat,
  required double lng,
  required double radiusKm,
}) async {
  // Calculer bounding box pour la recherche
  // Appeler API backend avec lat/lng/radius
}
```

### Auto-Generate Receipt
```dart
// Après transaction réussie, générer reçu automatiquement
Future<Receipt> generateReceipt(Transaction transaction) async {
  final receipt = Receipt.fromTransaction(transaction);
  await _receiptService.createReceipt(receipt);
  return receipt;
}
```

---

## Ordre de Priorité

1. **P0 - Essentiel:**
   - Propriétés disponibles avec filtres
   - Recherche par lieu
   - Transactions Flooz/Tmoney
   - Génération reçus

2. **P1 - Important:**
   - Favoris
   - Notifications
   - Chat avec agent/propriétaire/admin

3. **P2 - Complémentaire:**
   - Rating automatique
   - Galerie auto-scroll
   - Help WhatsApp

---

## Tests Requís

- [ ] Test filtres propriétés
- [ ] Test recherche GPS (5-10km)
- [ ] Test transaction Flooz/Tmoney
- [ ] Test génération reçu PDF
- [ ] Test notifications
- [ ] Test chat avec agent/propriétaire

