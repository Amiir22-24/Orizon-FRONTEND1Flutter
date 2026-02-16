# BRAINSTORM_PLAN - COMPLETE CLIENT DASHBOARD REPLACEMENT

## User Requirements Summary

The user wants to COMPLETELY REPLACE the existing client dashboard with a new dashboard containing ONLY the following sections:

### 1. PROPRIÉTÉS DISPONIBLES (Properties Section)
- View all unoccupied properties created by all agents
- Filter properties by **structures/amenities** the property has
- **Add to favorites** functionality
- **Chat button** on each property to discuss with the agent

### 2. MES FAVORIS (Favorites Section)
- View only non-occupied properties that the client has favorited
- Each favorite shows the property details
- Chat button to communicate with the agent

### 3. NOTIFICATIONS Section
- Chatbot message notification
- Occupancy validation completion notification
- Notification when a favorited property becomes occupied
- Successful transaction notification

### 4. TRANSACTIONS Section
- Flooz or Tmoney payment to property owner
- **Automatic receipt generation** after each transaction

### 5. REÇUS (Receipts Section)
- List of all generated receipts
- Sort by newest or oldest

### 6. DISCUSSIONS/CHATBOT Section
- Different chat boxes for different agents
- Each chat box shows:
  - Agent's name
  - Property details the client is interested in

### 7. AIDE/SUPPORT Section
- **Direct chat with admin**
- **WhatsApp button** that opens WhatsApp for direct support

### 8. POST-OCCUPANCY CHAT (After validation)
- After validating property occupation, client can chat with:
  - Agent
  - Owner
  - Admin
- Via a redirect button to their respective chat conversations

---

## Current Implementation Analysis

### Existing Files (to be replaced/modified):
1. `lib/features/client/screens/client_dashboard_screen.dart` - Main dashboard
2. `lib/features/client/screens/client_properties_filter_screen.dart` - Properties with filters
3. `lib/features/client/screens/client_favorites_screen.dart` - Favorites
4. `lib/features/client/screens/client_notifications_screen.dart` - Notifications
5. `lib/features/client/screens/client_transactions_screen.dart` - Transactions
6. `lib/features/client/screens/client_receipts_screen.dart` - Receipts
7. `lib/features/client/screens/client_help_screen.dart` - Help/Support
8. `lib/features/client/screens/client_occupancy_detail_screen.dart` - Occupancy details with chat

### Existing Support Files:
- `lib/core/providers/notification_provider.dart`
- `lib/core/providers/property_provider.dart`
- `lib/core/providers/chat_provider.dart`
- `lib/core/providers/payment_provider.dart`
- `lib/core/services/notification_service.dart`
- `lib/core/services/chat_service.dart`
- `lib/core/services/payment_service.dart`
- `lib/core/services/receipt_service.dart`

---

## NEW NAVIGATION STRUCTURE

### Option A: Drawer Navigation (Recommended)
A navigation drawer with icons and labels for each section:

```
┌─────────────────────────────┐
│     ORIZON IMMOBILIER       │
│     ───────────────         │
│  👤 Client Name              │
├─────────────────────────────┤
│ 🏠 Propriétés               │ → Shows all available properties
├─────────────────────────────┤
│ ❤️ Mes Favoris               │ → Shows only favorite non-occupied properties
├─────────────────────────────┤
│ 🔔 Notifications             │ → Shows all client notifications
├─────────────────────────────┤
│ 💰 Transactions             │ → Payment to owner + receipt generation
├─────────────────────────────┤
│ 📄 Reçus                    │ → All receipts (newest/oldest)
├─────────────────────────────┤
│ 💬 Discussions              │ → Agent chats with property details
├─────────────────────────────┤
│ ❓ Aide                     │ → Admin chat + WhatsApp
├─────────────────────────────┤
│ 👤 Mon Occupation           │ → (If has active contract) Chat with agent/owner/admin
├─────────────────────────────┤
│ 🚪 Déconnexion              │
└─────────────────────────────┘
```

### Header Bar
```
┌────────────────────────────────────────┐
│ ☰  ORIZON    │  [User]  │  [Notif Bell] │
└────────────────────────────────────────┘
```

---

## IMPLEMENTATION PLAN

### Phase 1: Create New Dashboard Structure
1. Create `ClientDashboardScreen` with drawer navigation
2. Create section screens:
   - `ClientAvailablePropertiesScreen` - All unoccupied properties
   - `ClientFavoritesScreen` - Only non-occupied favorites
   - `ClientNotificationsScreen` - Filtered notifications
   - `ClientTransactionsScreen` - Payment to owner
   - `ClientReceiptsScreen` - Receipt list
   - `ClientDiscussionsScreen` - Agent chats
   - `ClientHelpScreen` - Admin chat + WhatsApp
   - `ClientOccupancyChatScreen` - Post-occupancy chat

### Phase 2: Implement Available Properties Screen
- Show only `isOccupied = false` properties
- Filter by amenities (WiFi, Parking, Piscine, etc.)
- Heart button to add/remove favorites
- Chat button to start conversation with agent
- Property card showing:
  - Image
  - Title
  - Location
  - Price
  - Amenities icons
  - Favorite button
  - Chat button
  - View details button

### Phase 3: Implement Favorites Screen
- Only show `isOccupied = false` favorited properties
- Each property card has:
  - Property details
  - Chat button with agent
  - Remove from favorites option

### Phase 4: Implement Notifications Screen
- Filter notifications by type:
  - `chatbot` - New messages
  - `occupancy_validated` - Occupation validated
  - `favorite_occupied` - Favorite property taken
  - `transaction_success` - Payment successful

### Phase 5: Implement Transactions Screen
- Show occupied properties (with payment due)
- Select property to pay
- Choose payment method (Flooz/Tmoney)
- Process payment
- **Auto-generate receipt** after successful payment

### Phase 6: Implement Receipts Screen
- List all receipts
- Sort by date (newest first/last)
- View receipt details
- Download/Share receipt

### Phase 7: Implement Discussions Screen
- List all conversations with agents
- Each conversation shows:
  - Agent name (e.g., " Discussions avec Agent Dupont")
  - Property details (e.g., "Appartement T3 - Cocody")
- Tap to open chat
- Start new conversation from property

### Phase 8: Implement Help Screen
- Admin chat section
- WhatsApp button (opens WhatsApp with predefined message)

### Phase 9: Implement Post-Occupancy Chat
- Accessible when client has active occupation
- Three options:
  - Chat avec l'Agent
  - Chat avec le Propriétaire
  - Chat avec l'Admin

---

## FILE STRUCTURE

```
lib/features/client/
├── screens/
│   ├── client_dashboard_screen.dart      (NEW - Main dashboard with drawer)
│   ├── client_available_properties_screen.dart  (NEW - All properties)
│   ├── client_favorites_screen.dart      (MODIFIED - Only non-occupied)
│   ├── client_notifications_screen.dart  (MODIFIED - Specific notifications)
│   ├── client_transactions_screen.dart   (MODIFIED - Payment to owner)
│   ├── client_receipts_screen.dart       (MODIFIED - Receipt list)
│   ├── client_discussions_screen.dart    (NEW - Agent chats)
│   ├── client_help_screen.dart           (MODIFIED - Admin + WhatsApp)
│   └── client_occupancy_chat_screen.dart (NEW - Post-occupancy chat)
└── widgets/
    ├── property_card.dart                (NEW - Property card with chat button)
    ├── discussion_tile.dart              (NEW - Discussion with agent)
    └── notification_tile.dart            (MODIFIED - Specific types)
```

---

## SCREEN DETAILS

### 1. ClientAvailablePropertiesScreen

```dart
// Features:
- StreamBuilder/ListView of properties where isOccupied == false
- Filter bottom sheet with amenities checkboxes
- Search bar by city/name
- PropertyCard with:
  - Favorite icon (toggle)
  - Chat icon (starts conversation with agent)
  - View details button
```

### 2. ClientFavoritesScreen

```dart
// Features:
- Only show properties where:
  - Is in favorites list
  - AND isOccupied == false
- Each card has chat button
- Empty state: "Aucun favori disponible"
```

### 3. ClientNotificationsScreen

```dart
// Filter tabs:
- [Tous] [Messages] [Occupation] [Favoris] [Transactions]

// Notification types:
- chatbot: "Vous avez un nouveau message de l'agent..."
- occupancy_validated: "Votre occupation a été validée..."
- favorite_occupied: "Une propriété de vos favoris a été occupée..."
- transaction_success: "Votre transaction a été réussie..."
```

### 4. ClientTransactionsScreen

```dart
// Tab 1: Nouveau paiement
- List of occupied properties with due payment
- Select property
- Choose method: [Flooz] [Tmoney]
- Confirm payment
- Auto-generate receipt on success

// Tab 2: Historique
- List of past transactions
```

### 5. ClientReceiptsScreen

```dart
// Features:
- Sort toggle: [Plus récent] [Plus ancien]
- List of all receipts
- Each receipt shows:
  - Receipt number
  - Property title
  - Amount
  - Date
  - Payment method
- Tap to view full receipt
- Download/Share options
```

### 6. ClientDiscussionsScreen

```dart
// Features:
- List of conversations with agents
- Each conversation shows:
  - Agent avatar + name: "Agent [Name]"
  - Property preview: "[Property Type] - [City]"
  - Last message preview
  - Unread count badge
- FAB: "+" to start new conversation from properties
```

### 7. ClientHelpScreen

```dart
// Features:
- Section 1: Chat avec le Support (Admin)
  - Direct chat with admin
  - Category selection

- Section 2: WhatsApp
  - Large button "Contacter sur WhatsApp"
  - Opens WhatsApp with pre-filled message
```

### 8. ClientOccupancyChatScreen

```dart
// Only accessible when client has active occupation
// Features:
- Header: Property information
- Three large buttons:
  - [💬 Chat avec l'Agent]
  - [👤 Chat avec le Propriétaire]
  - [⚙️ Chat avec l'Admin]
- Each opens respective conversation
```

---

## KEY CHANGES FROM CURRENT IMPLEMENTATION

| Feature | Current | New |
|---------|---------|-----|
| Navigation | Bottom bar + PageView | Drawer only |
| Properties | All properties | Only unoccupied |
| Favorites | All favorites | Only non-occupied |
| Chat | Generic chat list | Agent-specific with property details |
| Transactions | Generic payments | Direct to owner with auto-receipt |
| Help | Generic help | Admin chat + WhatsApp direct |
| Occupancy | Separate screen | Integrated in drawer with chat options |
| Filters | Basic filters | Amenities-focused |

---

## NEXT STEPS

1. ✅ Create brainstorm plan (this file)
2. ⏳ Create TODO.md with implementation steps
3. ⏳ Implement ClientDashboardScreen (main structure)
4. ⏳ Implement ClientAvailablePropertiesScreen
5. ⏳ Implement ClientFavoritesScreen (updated)
6. ⏳ Implement ClientNotificationsScreen (updated)
7. ⏳ Implement ClientTransactionsScreen (updated)
8. ⏳ Implement ClientReceiptsScreen (updated)
9. ⏳ Implement ClientDiscussionsScreen (new)
10. ⏳ Implement ClientHelpScreen (updated)
11. ⏳ Implement ClientOccupancyChatScreen (new)
12. ⏳ Test and verify

---

## NOTES

- All data comes from existing providers/services
- No new backend API calls needed (use existing endpoints)
- Receipt generation happens on successful payment
- Chat conversations are created automatically when client chats with agent
- Post-occupancy chat only visible when client has active contract

