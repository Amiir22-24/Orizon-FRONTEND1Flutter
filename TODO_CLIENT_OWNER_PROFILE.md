# TODO: Client Owner Profile & Chat Feature Implementation

## Task Summary
Add the ability for clients to:
1. View owner's profile via matricule on property card
2. Click to see full owner profile
3. After occupancy validation, chat with the owner

## Implementation Steps

### Step 1: Create Owner Profile Model
- [ ] Update `lib/core/models/property.dart` - Ensure ownerMatricule is properly parsed
- [ ] Create `lib/core/models/owner.dart` - Full owner profile model with contact info

### Step 2: Create Client Owner Profile Screen
- [ ] Create `lib/features/client/screens/client_owner_profile_screen.dart`
  - Display owner avatar, name, matricule, phone
  - Show property details associated with owner
  - Contact options (chat button - only after occupancy)
  - WhatsApp contact option

### Step 3: Update Property Card for Clients
- [ ] Update `lib/features/client/widgets/client_property_card.dart`
  - Add owner matricule display under property info
  - Add "Voir le propriétaire" button alongside "Discuter" button
  - Make owner name clickable

### Step 4: Update Available Properties Screen
- [ ] Update `lib/features/client/screens/client_available_properties_screen.dart`
  - Pass onViewOwner callback to property card

### Step 5: Update Client Occupancy Chat Screen
- [ ] Update `lib/features/client/screens/client_occupancy_chat_screen.dart`
  - Add owner as chat option after occupancy validation
  - Show owner's contact information

### Step 6: Update Chat Service
- [ ] Update `lib/core/services/chat_service.dart`
  - Add method to start chat between client and owner
  - Handle owner-client conversations

### Step 7: Add Route
- [ ] Update `lib/main.dart`
  - Add route for client_owner_profile_screen

## Files to Create
1. `lib/core/models/owner.dart` - Owner model
2. `lib/features/client/screens/client_owner_profile_screen.dart` - Owner profile screen

## Files to Modify
1. `lib/features/client/widgets/client_property_card.dart`
2. `lib/features/client/screens/client_available_properties_screen.dart`
3. `lib/features/client/screens/client_occupancy_chat_screen.dart`
4. `lib/core/services/chat_service.dart`
5. `lib/main.dart`

## Notes
- The "Chat with Owner" button should only be enabled AFTER occupancy validation
- Before occupancy, show owner profile but disable chat option
- Use owner's matricule as identifier on property card

