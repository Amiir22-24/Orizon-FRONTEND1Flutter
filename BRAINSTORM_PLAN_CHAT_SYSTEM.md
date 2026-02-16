# BRAINSTORM PLAN - Comprehensive Feature Implementation

## Date: 2024
## Task: Admin Property Creation, Chat System, Automatic Ratings, Owner Registration

---

## PHASE 1: Remove Property Validation & Admin Property Creation

### 1.1 Backend Changes Required
- [ ] Modify `properties` table - remove `status` validation requirement
- [ ] Remove validation endpoint or make it optional
- [ ] Admin endpoint for property creation: `/admin/properties`
- [ ] Update API to show all properties (not just validated) to admin
- [ ] Create endpoint to check existing owner by phone/email: `/api/owners/check`

### 1.2 Frontend Changes Required
- [ ] Update `AdminProvider` to include `createProperty` method
- [ ] Create `AdminCreatePropertyScreen` - re-use `CreatePropertyScreen` with admin context
- [ ] Update `AdminPropertiesScreen` to show all properties (no validation tab)
- [ ] Remove validation requirement from `PropertyProvider`
- [ ] Show all properties in `HomeScreen` for all users

---

## PHASE 2: Chat/Conversation System

### 2.1 New Models Required
```dart
// lib/core/models/conversation.dart
class Conversation {
  final int id;
  final int propertyId;
  final int? clientId;
  final int? agentId;
  final int? adminId; // For oversight
  final String status; // 'active', 'closed'
  final DateTime createdAt;
  final DateTime? closedAt;
}

// lib/core/models/chat_message.dart
class ChatMessage {
  final int id;
  final int conversationId;
  final int senderId;
  final String senderType; // 'client', 'agent', 'admin'
  final String message;
  final String type; // 'text', 'visit_request', 'property_confirmed'
  final DateTime createdAt;
  final bool isRead;
}
```

### 2.2 New Services Required
- [ ] `ChatService` - manage conversations and messages
- [ ] `ConversationProvider` - state management for chats

### 2.3 New Screens Required
- [ ] `ChatListScreen` - list all conversations
- [ ] `ChatDetailScreen` - actual chat interface
- [ ] `PropertyChatScreen` - chat directly from property page

### 2.4 Features
- [ ] Client initiates chat from property page
- [ ] Agent receives notification of new chat
- [ ] Agent responds to client
- [ ] Admin can view all chats (read-only)
- [ ] Message types: text, visit_request, property_confirmed

---

## PHASE 3: Agent Owner Registration

### 3.1 New Model
```dart
// lib/core/models/pending_owner.dart
class PendingOwner {
  final int id;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String address;
  final String? city;
  final String? region;
  final int? existingOwnerId; // Null if new owner
  final int registeredBy; // Agent ID
  final DateTime createdAt;
}
```

### 3.2 Backend Endpoints Required
- [ ] `POST /agent/owners/register` - Register new owner
- [ ] `GET /agent/owners/check?phone=xxx&email=xxx` - Check existing owner
- [ ] `GET /agent/owners` - List registered owners

### 3.3 Frontend Changes Required
- [ ] Create `RegisterOwnerScreen` - Form for owner registration
- [ ] Update `AgentProvider` with owner registration methods
- [ ] Auto-assign property to existing owner when creating property

---

## PHASE 4: Automatic Star Rating System

### 4.1 Rating Logic
```dart
int calculateStarRating({
  required List<String> amenities,
  required String propertyType,
  required int bedrooms,
  required int bathrooms,
  required double? surfaceArea,
}) {
  int score = 0;
  
  // Base score by property type
  switch (propertyType) {
    case 'villa': score += 20; break;
    case 'appartment': score += 10; break;
    case 'studio': score += 5; break;
    default: score += 10;
  }
  
  // Amenities (each 5 points)
  List<String> premiumAmenities = [
    'piscine', 'garage', 'climatisation', 'furnished',
    'security', 'elevator', 'internet', 'balcon',
    'terrasse', 'jardin', 'guard'
  ];
  
  for (String amenity in amenities) {
    if (premiumAmenities.contains(amenity)) score += 5;
    else score += 2;
  }
  
  // Rooms
  score += (bedrooms ?? 0) * 5;
  score += (bathrooms ?? 0) * 3;
  
  // Surface area bonus
  if (surfaceArea != null) {
    if (surfaceArea > 200) score += 15;
    else if (surfaceArea > 100) score += 10;
    else if (surfaceArea > 50) score += 5;
  }
  
  // Convert score to stars (max 5)
  if (score >= 100) return 5;
  if (score >= 75) return 4;
  if (score >= 50) return 3;
  if (score >= 25) return 2;
  return 1;
}
```

### 4.2 Implementation
- [ ] Add `calculateStarRating` to `PropertyService`
- [ ] Call on property creation
- [ ] Store `starRating` in database
- [ ] Display stars in `PropertyCard` and `PropertyDetailsScreen`

---

## Files to Modify

### Core Models
- `lib/core/models/property.dart` - Add amenities, update starRating
- `lib/core/models/conversation.dart` - NEW
- `lib/core/models/chat_message.dart` - NEW
- `lib/core/models/pending_owner.dart` - NEW

### Services
- `lib/core/services/chat_service.dart` - NEW
- `lib/core/services/agent_service.dart` - Add owner registration
- `lib/core/services/admin_service.dart` - Add createProperty, checkOwner
- `lib/core/services/property_service.dart` - Add calculateStarRating

### Providers
- `lib/core/providers/chat_provider.dart` - NEW
- `lib/core/providers/admin_provider.dart` - Add createProperty
- `lib/core/providers/agent_provider.dart` - Add owner registration

### Screens
- `lib/features/admin/screens/admin_create_property_screen.dart` - NEW
- `lib/features/admin/screens/admin_properties_screen.dart` - Update
- `lib/features/chat/screens/chat_list_screen.dart` - NEW
- `lib/features/chat/screens/chat_detail_screen.dart` - NEW
- `lib/features/chat/screens/property_chat_screen.dart` - NEW
- `lib/features/agent/screens/register_owner_screen.dart` - NEW
- `lib/features/property_details/screens/property_details_screen.dart` - Add chat button
- `lib/features/home/screens/home_screen.dart` - Show all properties

### Widgets
- `lib/features/home/widgets/property_card.dart` - Show stars

---

## Dependencies to Add

Add to `pubspec.yaml`:
```yaml
# For real-time chat (optional - can use polling instead)
# socket_io_client: ^2.0.0

# Already in project
# cached_network_image: ^3.2.0
# provider: ^6.0.0
```

---

## Implementation Order

1. **PHASE 4 (Automatic Stars)** - Easiest, no new screens
2. **PHASE 1 (Remove Validation)** - Backend + simple UI updates
3. **PHASE 3 (Agent Owner Registration)** - New form + backend
4. **PHASE 2 (Chat System)** - Most complex, new screens

---

## Notes

- Backend API must be updated alongside frontend
- Consider using WebSockets for real-time chat (optional)
- Admin oversight means admin can READ all chats but not WRITE
- Star rating should be calculated BEFORE saving property

