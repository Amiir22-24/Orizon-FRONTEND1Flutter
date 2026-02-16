# TODO: Comprehensive Implementation Plan - Orizon Immo Application

## Overview
This document outlines all the features and improvements needed to implement the complete user requirements for the Orizon Immo Flutter application.

---

## PHASE 1: ADMIN DASHBOARD ENHANCEMENTS

### 1.1 User Management Section
**Files to Create/Modify:**
- `lib/features/admin/screens/admin_user_management_screen.dart` (NEW)
- `lib/features/admin/screens/admin_user_detail_screen.dart` (NEW)
- `lib/features/admin/screens/admin_user_report_screen.dart` (EXISTS - needs enhancement)

**Features:**
- [ ] List all users by type: Agents, Owners, Clients (Utilisateurs)
- [ ] User cards with avatar, name, email, phone, status
- [ ] Click on user → Navigate to user profile detail
- [ ] Profile view with:
  - Personal information
  - All activities history
  - Properties created (for agents/owners)
  - Transactions made
  - Conversations initiated
- [ ] Generate PDF report button for each user
- [ ] PDF report should include:
  - User profile info
  - Activity timeline
  - All properties created
  - All transactions
  - All conversations

**Admin Service Updates:**
- `lib/core/services/admin_service.dart`
  - `Future<UserReport> generateUserReport(int userId)`
  - `Future<User> getUserDetail(int userId)`
  - `Future<List<dynamic>> getUserActivities(int userId)`

---

### 1.2 Properties List Section (Admin)
**Files to Modify:**
- `lib/features/admin/screens/admin_all_properties_screen.dart` (EXISTS)
- `lib/features/admin/screens/admin_properties_by_date_screen.dart` (NEW)

**Features:**
- [ ] List all properties sorted from newest to oldest
- [ ] Filter by status: All, Available, Occupied
- [ ] Property cards with:
  - Main photo
  - Title, location, price
  - Status badge
  - Creation date
  - Owner/Agent info
- [ ] Click on property → View full details
- [ ] Admin can create properties directly

---

### 1.3 Notifications/Activity Feed Section (Admin)
**Files to Create:**
- `lib/features/admin/screens/admin_activity_feed_screen.dart` (NEW)
- `lib/features/admin/widgets/activity_tile.dart` (NEW)

**Features:**
- [ ] Real-time activity feed showing:
  - Property creation
  - Property deletion
  - User registration (any type)
  - Property occupancy validation
  - Transactions completed
  - Chat initiations (Client↔Agent, Client↔Owner)
- [ ] Group activities by date
- [ ] Filter by activity type
- [ ] Click on activity → Navigate to related item

**Activity Types to Track:**
- `property.created`
- `property.deleted`
- `property.occupied`
- `user.registered`
- `transaction.completed`
- `conversation.started`

---

### 1.4 Chat Conversations Section (Admin)
**Files to Modify:**
- `lib/features/admin/screens/admin_all_conversations_screen.dart` (EXISTS)
- `lib/features/admin/screens/admin_conversation_search_screen.dart` (NEW)

**Features:**
- [ ] Grid layout with conversation cards
- [ ] Card header shows: Client name + Agent/Owner name
- [ ] Search conversations by:
  - Client name
  - Agent name
  - Owner name
  - Property title
- [ ] Click conversation → View chat content (read-only, no intervention)
- [ ] Filter by:
  - All conversations
  - Client-Agent only
  - Client-Owner only
  - Open/Closed

---

### 1.5 Admin Property Creation
**Files to Modify:**
- `lib/features/admin/screens/admin_create_property_screen.dart` (NEW)
- `lib/features/property/screens/create_property_screen.dart` (EXISTS)

**Features:**
- [ ] Admin can create properties directly
- [ ] Same form as agent property creation
- [ ] Properties auto-approved (status = 'approved')

---

### 1.6 Contracts Section (Admin)
**Files to Modify:**
- `lib/features/admin/screens/admin_contracts_screen.dart` (EXISTS)
- `lib/features/admin/screens/admin_contract_detail_screen.dart` (EXISTS)

**Features:**
- [ ] List all occupancy contracts
- [ ] Contract cards show:
  - Property title
  - Client name
  - Owner name
  - Contract status
  - Uploaded contract document
- [ ] Download/view contract PDF
- [ ] Filter by status

---

### 1.7 Statistics Dashboard Cards (Admin)
**Files to Modify:**
- `lib/features/admin/screens/admin_dashboard_screen.dart` (EXISTS)

**Features:**
- [ ] Add stat cards showing:
  - Total registered properties
  - Properties not yet occupied
  - Active agents count
  - Owners count
  - Occupied properties count
  - Completed transactions count

---

## PHASE 2: AGENT DASHBOARD ENHANCEMENTS

### 2.1 Properties Section
**Files to Modify:**
- `lib/features/agent/screens/agent_properties_screen.dart` (EXISTS)

**Features:**
- [ ] Section for occupied properties
- [ ] Section for available (not occupied) properties
- [ ] Visual separation between two sections
- [ ] Quick toggle/filter

---

### 2.2 Chat Conversations Section (Agent)
**Files to Modify:**
- `lib/features/agent/screens/agent_chat_list_screen.dart` (NEW)
- `lib/features/chat/screens/chat_list_screen.dart` (EXISTS)

**Features:**
- [ ] Grid layout with chat cards
- [ ] Card header shows: Client name
- [ ] Each card represents chat with ONE client
- [ ] Property info in card subtitle
- [ ] Click → Open chat detail with that client
- [ ] Filter by: All, Active, Closed

---

### 2.3 Notifications Section (Agent)
**Files to Modify:**
- `lib/features/agent/screens/agent_notifications_screen.dart` (NEW)

**Features:**
- [ ] Notification types:
  - Chat message received from client
  - Property occupancy validation
- [ ] Click notification → Navigate to related content

---

## PHASE 3: OWNER DASHBOARD ENHANCEMENTS

### 3.1 Properties Section
**Files to Modify:**
- `lib/features/owner/screens/owner_properties_screen.dart` (EXISTS)

**Features:**
- [ ] Section for available (not occupied) properties
- [ ] Section for occupied properties
- [ ] Click occupied property → View:
  - Occupant profile info
  - Agent who created the property
- [ ] Click available property → View details

---

### 3.2 Agents Who Created Properties for Owner
**Files to Create:**
- `lib/features/owner/screens/owner_agents_screen.dart` (NEW)
- `lib/features/owner/screens/owner_agent_properties_screen.dart` (NEW)

**Features:**
- [ ] List agents who created properties on owner's behalf
- [ ] Click agent → View all properties created by that agent
- [ ] Agent card shows:
  - Agent name
  - Number of properties created
  - Properties list

---

### 3.3 Occupants Section (Owner)
**Files to Create:**
- `lib/features/owner/screens/owner_occupants_screen.dart` (NEW)

**Features:**
- [ ] List all clients occupying owner's properties
- [ ] Click occupant → View:
  - Occupant profile
  - Property being occupied
  - Contract details

---

### 3.4 Transactions Section (Owner)
**Files to Modify:**
- `lib/features/owner/screens/owner_transactions_screen.dart` (NEW)
- `lib/features/owner/screens/owner_transaction_detail_screen.dart` (NEW)

**Features:**
- [ ] List all TMoney/Flooz transactions to owner's accounts
- [ ] Transaction info:
  - Client info (identifying details)
  - Amount
  - Payment method (TMoney/Flooz)
  - Date/time
  - Status
- [ ] Click transaction → View details
- [ ] Client identification in transaction

---

### 3.5 Chat Conversations Section (Owner)
**Files to Modify:**
- `lib/features/owner/screens/owner_chat_list_screen.dart` (NEW)

**Features:**
- [ ] Grid layout with chat cards
- [ ] Card header shows: Client name
- [ ] Each card represents chat with ONE client occupying property
- [ ] Click → Open chat detail

---

### 3.6 Notifications Section (Owner)
**Files to Create:**
- `lib/features/owner/screens/owner_notifications_screen.dart` (NEW)

**Features:**
- [ ] Notification types:
  - Chat message from client
  - Property occupancy validation

---

## PHASE 4: CLIENT DASHBOARD ENHANCEMENTS

### 4.1 Properties Section with Filters
**Files to Modify:**
- `lib/features/client/screens/client_dashboard_screen.dart` (EXISTS)
- `lib/features/client/screens/client_properties_filter_screen.dart` (NEW)

**Features:**
- [ ] List all available properties (not occupied)
- [ ] Search/filter by:
  - Amenities/structures (WiFi, parking, etc.)
  - Location via Google Maps
  - Property name
- [ ] Favorites functionality
- [ ] Property cards with:
  - Photo carousel (auto-scroll if >1 photo)
  - Star rating (1-5)
  - Location info
  - Price
  - Chat button with agent
- [ ] Click property → View full details

---

### 4.2 Favorites Section
**Files to Modify:**
- `lib/features/favorites/screens/favorites_screen.dart` (EXISTS)

**Features:**
- [ ] Show only favorite properties
- [ ] Update when property becomes occupied (remove from favorites)
- [ ] Notify user if favorited property is occupied

---

### 4.3 Notifications Section (Client)
**Files to Modify:**
- `lib/features/client/screens/client_notifications_screen.dart` (NEW)

**Features:**
- [ ] Notification types:
  - New chat message
  - Occupancy validation completed
  - Favorited property occupied
  - Transaction successful to property owner

---

### 4.4 Transactions Section (Client)
**Files to Create:**
- `lib/features/client/screens/client_transactions_screen.dart` (NEW)
- `lib/features/client/screens/client_receipts_screen.dart` (NEW)

**Features:**
- [ ] Perform TMoney/Flooz transactions to property owner
- [ ] Auto-generate receipt after transaction
- [ ] Receipts list (sorted newest to oldest)
- [ ] Download/view receipts

---

### 4.5 Chat Section (Client)
**Files to Modify:**
- `lib/features/client/screens/client_chat_list_screen.dart` (NEW)

**Features:**
- [ ] Grid layout with chat cards
- [ ] Card header shows: Agent name + Property details
- [ ] Each card represents chat with ONE agent
- [ ] Click → Open chat detail
- [ ] After property occupancy:
  - Add chat with Agent
  - Add chat with Owner
  - Add chat with Admin

---

### 4.6 Help Section (Client)
**Files to Create:**
- `lib/features/client/screens/client_help_screen.dart` (NEW)

**Features:**
- [ ] Direct chat with Admin
- [ ] WhatsApp contact button (opens WhatsApp)

---

## PHASE 5: PROPERTY ENHANCEMENTS

### 5.1 Google Maps Integration
**Files to Modify:**
- `lib/features/property/screens/create_property_screen.dart`
- `lib/features/property/screens/create_property_stepper_screen.dart`
- `lib/features/property/widgets/google_maps_picker.dart` (NEW)

**Features:**
- [ ] Replace manual latitude/longitude input
- [ ] Google Maps place picker integration
- [ ] Search location by name
- [ ] Pin selection on map
- [ ] Auto-fill address from selected location

**Dependencies to add to `pubspec.yaml`:**
```yaml
google_maps_flutter: ^2.5.0
geocoding: ^2.1.0
geolocator: ^11.0.0
flutter_localization: ^0.2.0
```

---

### 5.2 Owner Matricule Display
**Files to Modify:**
- `lib/features/property/screens/create_property_screen.dart`
- `lib/features/property_details/screens/property_details_screen.dart`
- `lib/features/client/screens/client_dashboard_screen.dart`

**Features:**
- [ ] Input owner matricule when creating property
- [ ] Display owner matricule on property card
- [ ] Client can view owner profile via button
- [ ] Auto-fill owner info from matricule

---

### 5.3 Auto Star Rating System
**Files to Create:**
- `lib/core/utils/property_rating_calculator.dart` (NEW)

**Features:**
- [ ] Calculate stars (1-5) based on:
  - Number of amenities
  - Quality of amenities
  - Property condition
  - Location quality
  - Size (surface area)
- [ ] Formula: Base score + amenities bonus + condition bonus
- [ ] Display stars on property card and details

**Star Rating Criteria:**
- 1 star: Basic amenities (electricity, water)
- 2 stars: Basic + 1-2 extra amenities
- 3 stars: Basic + 3-4 amenities
- 4 stars: Basic + 5-6 amenities + good condition
- 5 stars: All amenities + excellent condition + prime location

---

### 5.4 Property Photo Gallery
**Files to Modify:**
- `lib/features/property_details/widgets/property_gallery.dart` (EXISTS)

**Features:**
- [ ] Auto-scroll carousel if >1 photo
- [ ] Smooth animation between photos
- [ ] Photo counter (1/5)
- [ ] Tap to view full screen
- [ ] Swipe to navigate

---

### 5.5 Location-Based Search
**Files to Modify:**
- `lib/features/search/screens/search_screen.dart` (EXISTS)

**Features:**
- [ ] Search properties by location name
- [ ] Google Maps proximity search (5-10 km radius)
- [ ] Show nearby available properties
- [ ] Distance calculation from user's location

---

## PHASE 6: REGISTRATION ENHANCEMENTS

### 6.1 Owner Matricule Auto-Generation
**Files to Modify:**
- `lib/features/auth/screens/register_screen.dart` (EXISTS)
- `lib/core/services/auth_service.dart` (EXISTS)

**Features:**
- [ ] Auto-generate matricule for owner registration
- [ ] Format: `PROP-YYYY-XXXXXX` or similar
- [ ] Display matricule on owner profile
- [ ] Store in database

---

## PHASE 7: CONTRACTS & TRANSACTIONS

### 7.1 Occupancy Contract Upload
**Files to Modify:**
- `lib/features/property/screens/occupancy_screen.dart` (EXISTS)

**Features:**
- [ ] Upload PDF contract during occupancy validation
- [ ] Store contract URL in database
- [ ] View/download contract from contract list

---

### 7.2 Auto-Receipt Generation
**Files to Create:**
- `lib/core/utils/receipt_generator.dart` (NEW)

**Features:**
- [ ] Generate PDF receipt after transaction
- [ ] Receipt includes:
  - Transaction ID
  - Date/time
  - Amount
  - Payment method
  - Sender info
  - Receiver info
  - Property info
- [ ] Downloadable format

---

## PHASE 8: BACKEND API ENDPOINTS

### 8.1 New Endpoints Required

**Users:**
- `GET /admin/users/{userId}/report` - Generate user activity report
- `GET /admin/users/{userId}/activities` - Get user activities

**Activities:**
- `GET /admin/activities` - Get all platform activities
- `GET /admin/activities/types/{type}` - Filter by activity type

**Properties:**
- `GET /properties/search/location` - Search by location
- `GET /properties/search/nearby` - Get nearby properties

**Conversations:**
- `GET /admin/conversations/search` - Search conversations
- `POST /conversations/{id}/messages` - Send message (already exists)

**Reports:**
- `GET /reports/user/{userId}` - User activity report PDF
- `GET /reports/property/{propertyId}` - Property report PDF
- `GET /receipts/{transactionId}` - Transaction receipt PDF

---

## DEPENDENCIES TO ADD

```yaml
# pubspec.yaml additions:

# PDF Generation
flutter_pdfview: ^1.3.1
pdf: ^3.10.4
printing: ^5.11.0

# Google Maps
google_maps_flutter: ^2.5.0
geocoding: ^2.1.0
geolocator: ^11.0.0

# Image/Camera
image_picker: ^1.0.4
cached_network_image: ^3.3.0

# Date/Time
intl: ^0.19.0

# URL Launcher (for WhatsApp, etc.)
url_launcher: ^6.2.1

# Local Notifications
flutter_local_notifications: ^16.3.0

# File Handling
path_provider: ^2.1.1
open_file: ^3.3.2

# HTTP/Network
dio: ^5.4.0
```

---

## FILE STRUCTURE SUMMARY

```
lib/
├── core/
│   ├── models/
│   │   ├── activity.dart (NEW)
│   │   ├── user_report.dart (NEW)
│   │   └── receipt.dart (NEW)
│   ├── providers/
│   │   ├── activity_provider.dart (NEW)
│   │   └── receipt_provider.dart (NEW)
│   ├── services/
│   │   ├── activity_service.dart (NEW)
│   │   └── report_service.dart (EXISTS - needs update)
│   └── utils/
│       ├── property_rating_calculator.dart (NEW)
│       └── receipt_generator.dart (NEW)
├── features/
│   ├── admin/
│   │   ├── screens/
│   │   │   ├── admin_user_management_screen.dart (NEW)
│   │   │   ├── admin_user_detail_screen.dart (NEW)
│   │   │   ├── admin_activity_feed_screen.dart (NEW)
│   │   │   ├── admin_conversation_search_screen.dart (NEW)
│   │   │   └── admin_create_property_screen.dart (NEW)
│   │   └── widgets/
│   │       └── activity_tile.dart (NEW)
│   ├── agent/
│   │   ├── screens/
│   │   │   ├── agent_chat_list_screen.dart (NEW)
│   │   │   └── agent_notifications_screen.dart (NEW)
│   ├── client/
│   │   ├── screens/
│   │   │   ├── client_properties_filter_screen.dart (NEW)
│   │   │   ├── client_notifications_screen.dart (NEW)
│   │   │   ├── client_transactions_screen.dart (NEW)
│   │   │   ├── client_receipts_screen.dart (NEW)
│   │   │   ├── client_chat_list_screen.dart (NEW)
│   │   │   └── client_help_screen.dart (NEW)
│   ├── owner/
│   │   ├── screens/
│   │   │   ├── owner_properties_screen.dart (EXISTS - needs update)
│   │   │   ├── owner_agents_screen.dart (NEW)
│   │   │   ├── owner_agent_properties_screen.dart (NEW)
│   │   │   ├── owner_occupants_screen.dart (NEW)
│   │   │   ├── owner_transactions_screen.dart (NEW)
│   │   │   ├── owner_transaction_detail_screen.dart (NEW)
│   │   │   ├── owner_chat_list_screen.dart (NEW)
│   │   │   └── owner_notifications_screen.dart (NEW)
│   └── property/
│       ├── screens/
│       │   └── create_property_screen.dart (NEEDS UPDATE)
│       └── widgets/
│           └── google_maps_picker.dart (NEW)
```

---

## IMPLEMENTATION PRIORITY

### HIGH PRIORITY (Must have):
1. Admin user management with profiles and reports
2. Admin activity feed
3. Agent properties by occupancy status
4. Client property search with filters
5. Client favorites
6. Property Google Maps location selection
7. Auto star rating for properties
8. Owner transactions display
9. Owner occupant profiles

### MEDIUM PRIORITY (Should have):
1. Admin chat search functionality
2. Agent chat list with clients
3. Client chat list with agents
4. Client transactions and receipts
5. Help/WhatsApp section for clients
6. Owner agents management
7. Property photo auto-scroll

### LOW PRIORITY (Nice to have):
1. Real-time notifications
2. Deep linking
3. Advanced analytics
4. Multi-language support
5. Dark mode

---

## COMPLETION TRACKING

| Feature | Status | Files Modified | Notes |
|---------|--------|----------------|-------|
| Admin User Management | ⏳ Pending | | |
| Admin Activity Feed | ⏳ Pending | | |
| Admin Property List | ⏳ Pending | | |
| Admin Chat Search | ⏳ Pending | | |
| Agent Properties (Occupied/Available) | ⏳ Pending | | |
| Agent Chat List | ⏳ Pending | | |
| Owner Properties | ⏳ Pending | | |
| Owner Transactions | ⏳ Pending | | |
| Owner Occupants | ⏳ Pending | | |
| Client Property Search | ⏳ Pending | | |
| Client Favorites | ⏳ Pending | | |
| Client Transactions | ⏳ Pending | | |
| Google Maps Integration | ⏳ Pending | | |
| Auto Star Rating | ⏳ Pending | | |
| Owner Matricule | ⏳ Pending | | |
| PDF Receipts | ⏳ Pending | | |

---

*Last Updated: ${new Date().toISOString()}*
*Project: Orizon Immo Mobile Application*

