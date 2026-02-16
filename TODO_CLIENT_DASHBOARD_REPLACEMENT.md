# TODO - Complete Client Dashboard Replacement

## Overview
Replace the entire client dashboard with a new navigation structure using a drawer. Implement all 8 sections as specified by the user.

---

## PHASE 1: Main Dashboard Structure

### 1.1 Create New ClientDashboardScreen
- [ ] Create `lib/features/client/screens/client_dashboard_screen.dart` (replace existing)
- [ ] Implement drawer navigation with 8 menu items
- [ ] Add header with user info
- [ ] Add notification badge on bell icon
- [ ] Remove bottom navigation bar (use drawer only)

### 1.2 Menu Items Structure
```dart
Drawer Items:
1. 🏠 Propriétés → ClientAvailablePropertiesScreen
2. ❤️ Mes Favoris → ClientFavoritesScreen
3. 🔔 Notifications → ClientNotificationsScreen
4. 💰 Transactions → ClientTransactionsScreen
5. 📄 Reçus → ClientReceiptsScreen
6. 💬 Discussions → ClientDiscussionsScreen
7. ❓ Aide → ClientHelpScreen
8. 🚪 Déconnexion → Logout
```

---

## PHASE 2: Properties Section (ClientAvailablePropertiesScreen)

### 2.1 Create Screen
- [ ] Create `lib/features/client/screens/client_available_properties_screen.dart`
- [ ] Show only `isOccupied == false` properties
- [ ] Add search bar (by city, title)

### 2.2 Implement Filter Bottom Sheet
- [ ] Add amenities filter (WiFi, Parking, Piscine, Climatisation, etc.)
- [ ] Add property type filter (Appartement, Maison, Studio, Villa, Chambre)
- [ ] Add price range filter
- [ ] Add location filter

### 2.3 Create Property Card with Chat Button
- [ ] Create `lib/features/client/widgets/client_property_card.dart`
- [ ] Show property image, title, location, price
- [ ] Add favorite heart icon (toggle)
- [ ] Add chat icon button (opens conversation with agent)
- [ ] Show amenities chips
- [ ] Show star rating

### 2.4 Integration
- [ ] Use PropertyProvider to fetch properties
- [ ] Filter locally for `isOccupied == false`
- [ ] Connect favorite toggle to FavoriteProvider
- [ ] Connect chat button to ChatProvider

---

## PHASE 3: Favorites Section (ClientFavoritesScreen)

### 3.1 Update Screen
- [ ] Modify `lib/features/client/screens/client_favorites_screen.dart`
- [ ] Filter favorites: `isFavorite == true AND isOccupied == false`
- [ ] Add empty state: "Aucun favori disponible"

### 3.2 Update Property Card
- [ ] Same card as Phase 2 with chat button
- [ ] Show status badge (Available/Occupied - but we only show available)

---

## PHASE 4: Notifications Section (ClientNotificationsScreen)

### 4.1 Update Screen
- [ ] Modify `lib/features/client/screens/client_notifications_screen.dart`
- [ ] Filter by notification type:
  - `chatbot` - Messages from agents
  - `occupancy_validated` - Occupation validated
  - `favorite_occupied` - Favorite property taken
  - `transaction_success` - Payment successful

### 4.2 Notification Tiles
- [ ] Update notification tile to show type-specific icons
- [ ] Add action buttons based on notification type
- [ ] Add swipe to delete

---

## PHASE 5: Transactions Section (ClientTransactionsScreen)

### 5.1 Update Screen
- [ ] Modify `lib/features/client/screens/client_transactions_screen.dart`
- [ ] Tab 1: "Nouveau Paiement"
- [ ] Tab 2: "Historique"

### 5.2 Payment Flow
- [ ] List occupied properties (where client has active contract)
- [ ] Show rent amount and due date
- [ ] Payment method selection (Flooz/Tmoney)
- [ ] Process payment

### 5.3 Auto-Receipt Generation
- [ ] On successful payment, call ReceiptService.generateReceipt()
- [ ] Show receipt preview dialog
- [ ] Offer PDF download

---

## PHASE 6: Receipts Section (ClientReceiptsScreen)

### 6.1 Update Screen
- [ ] Modify `lib/features/client/screens/client_receipts_screen.dart`
- [ ] Sort toggle: [Plus récent] [Plus ancien]
- [ ] Group receipts by date

### 6.2 Receipt Card
- [ ] Show receipt number, property, amount, date
- [ ] Tap to view full details
- [ ] Download/Share buttons

---

## PHASE 7: Discussions Section (ClientDiscussionsScreen)

### 7.1 Create New Screen
- [ ] Create `lib/features/client/screens/client_discussions_screen.dart`
- [ ] Show all conversations with agents

### 7.2 Discussion List Item
- [ ] Agent avatar + name: "Agent Dupont"
- [ ] Property preview: "Appartement T3 - Cocody"
- [ ] Last message
- [ ] Unread count badge

### 7.3 Conversation Tile
- [ ] Create `lib/features/client/widgets/conversation_tile.dart`
- [ ] Show agent name and property details
- [ ] Navigate to ChatDetailScreen on tap

---

## PHASE 8: Help Section (ClientHelpScreen)

### 8.1 Update Screen
- [ ] Modify `lib/features/client/screens/client_help_screen.dart`
- [ ] Section 1: Chat avec le Support (Admin)
- [ ] Section 2: WhatsApp button

### 8.2 WhatsApp Integration
- [ ] Add `url_launcher` package if not present
- [ ] Create WhatsApp opening function
- [ ] Pre-fill message: "Bonjour Orizon, j'ai besoin d'aide..."

---

## PHASE 9: Post-Occupancy Chat (ClientOccupancyChatScreen)

### 9.1 Create New Screen
- [ ] Create `lib/features/client/screens/client_occupancy_chat_screen.dart`
- [ ] Only show when client has active contract

### 9.2 Chat Options
- [ ] Chat avec l'Agent button
- [ ] Chat avec le Propriétaire button
- [ ] Chat avec l'Admin button

### 9.3 Integration
- [ ] Check ContractProvider for active contract
- [ ] Get agent_id, owner_id from contract
- [ ] Create/open conversations with respective parties

---

## PHASE 10: Supporting Widgets

### 10.1 Create ClientPropertyCard
- [ ] `lib/features/client/widgets/client_property_card.dart`
- [ ] Image with hero animation
- [ ] Favorite button
- [ ] Chat button
- [ ] View details button
- [ ] Amenities row

### 10.2 Create DiscussionTile
- [ ] `lib/features/client/widgets/discussion_tile.dart`
- [ ] Agent info + property info
- [ ] Last message preview

### 10.3 Update NotificationTile
- [ ] `lib/features/client/widgets/client_notification_tile.dart`
- [ ] Type-specific styling
- [ ] Action buttons

---

## PHASE 11: Providers Updates (if needed)

### 11.1 PropertyProvider
- [ ] Add method `fetchAvailableProperties()` (filter isOccupied == false)

### 11.2 ChatProvider
- [ ] Add method `startConversationWithAgent(propertyId, agentId)`
- [ ] Add method `getConversationsWithAgent()`

### 11.3 NotificationProvider
- [ ] Add method `fetchClientNotifications()` with type filtering

### 11.4 PaymentProvider
- [ ] Add method `processOwnerPayment(propertyId, amount, method)`
- [ ] Add method `generateReceipt(transactionId)`

---

## PHASE 12: Testing & Verification

### 12.1 Manual Testing
- [ ] Test property listing and filtering
- [ ] Test favorite add/remove
- [ ] Test chat initiation from property
- [ ] Test notification types
- [ ] Test payment flow
- [ ] Test receipt generation
- [ ] Test discussion list
- [ ] Test WhatsApp integration
- [ ] Test post-occupancy chat

### 12.2 Edge Cases
- [ ] No properties available
- [ ] No favorites
- [ ] No notifications
- [ ] No transactions
- [ ] No receipts
- [ ] No active occupation (hide chat section)

---

## DEPENDENCIES

### New Packages Needed
- [ ] `url_launcher: ^6.2.0` (for WhatsApp)
- [ ] `flutter_html: ^3.0.0` (optional, for receipt rendering)

### Existing Packages (verify)
- [ ] `provider: ^6.1.0`
- [ ] `intl: ^0.19.0`
- [ ] `cached_network_image: ^3.3.0`
- [ ] `shared_preferences: ^2.2.0`

---

## IMPLEMENTATION ORDER

1. Create new ClientDashboardScreen with drawer
2. Create ClientAvailablePropertiesScreen + PropertyCard
3. Update ClientFavoritesScreen
4. Update ClientNotificationsScreen
5. Update ClientTransactionsScreen + receipt generation
6. Update ClientReceiptsScreen
7. Create ClientDiscussionsScreen
8. Update ClientHelpScreen + WhatsApp
9. Create ClientOccupancyChatScreen
10. Test everything

---

## NOTES

- Keep existing screens as backups until new ones are verified
- Use existing providers/services - no new backend needed
- Receipt generation is automatic after successful payment
- Chat conversations are created automatically when needed
- Post-occupancy chat only visible when contract is active

