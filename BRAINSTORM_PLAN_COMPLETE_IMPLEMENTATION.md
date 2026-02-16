# BRAINSTORM PLAN - Complete Orizon Immo Application Implementation

## Overview
This document provides a comprehensive analysis and implementation plan for the Orizon Immo real estate/rental mobile application based on user requirements in French.

---

## PHASE 1: ADMIN DASHBOARD - Complete Implementation

### 1.1 User Management Section
**Requirements:**
- List all users by type: Agents, Owners, Clients
- Click on user → View profile with PDF report generation
- PDF report includes: all user activities, properties created, transactions, conversations

**Files to Create/Modify:**
- `lib/features/admin/screens/admin_users_screen.dart` (EXISTS - needs enhancement)
- `lib/features/admin/screens/admin_user_detail_screen.dart` (EXISTS - needs enhancement)
- `lib/features/admin/screens/admin_user_report_screen.dart` (EXISTS)
- `lib/core/services/admin_service.dart` (needs `generateUserReport` method)

**Features to Add:**
- [ ] Tabbed view: Agents | Owners | Clients
- [ ] User cards with avatar, name, type badge, status
- [ ] Search/filter users
- [ ] Profile page with:
  - Personal info
  - Activity timeline
  - Properties list
  - Transactions list
  - Conversations list
- [ ] PDF generation button

### 1.2 Properties List Section (Admin)
**Requirements:**
- List all properties sorted newest to oldest
- Admin can create properties

**Files to Modify:**
- `lib/features/admin/screens/admin_all_properties_screen.dart` (EXISTS)
- Add creation capability to admin dashboard

**Features:**
- [ ] Sort by creation date (newest first)
- [ ] Filter: All | Available | Occupied
- [ ] Property cards with photo carousel
- [ ] Admin property creation section
- [ ] Auto star rating display

### 1.3 Notifications/Activity Feed Section (Admin)
**Requirements:**
- View all platform activities:
  - Property creation/deletion
  - User registration
  - Transactions
  - Chat initiations (Client↔Agent, Client↔Owner)
  - Property occupancy validation

**Files to Modify:**
- `lib/features/admin/screens/admin_activity_feed_screen.dart` (EXISTS)
- `lib/features/admin/screens/admin_dashboard_screen.dart` (add section)

**Features:**
- [ ] Real-time activity feed
- [ ] Activity types filter
- [ ] Group by date
- [ ] Click activity → Navigate to related item

### 1.4 Chat Conversations Section (Admin)
**Requirements:**
- Grid layout with conversation cards
- Card header: Client name + Agent/Owner name
- Search by name
- View chat content (read-only, no intervention)

**Files to Modify:**
- `lib/features/admin/screens/admin_all_conversations_screen.dart` (EXISTS)
- `lib/features/admin/screens/admin_conversation_search_screen.dart` (EXISTS)

**Features:**
- [ ] Grid card layout
- [ ] Search bar for conversations
- [ ] Filter: All | Client-Agent | Client-Owner
- [ ] Read-only chat view
- [ ] No intervention capability

### 1.5 Admin Property Creation
**Requirements:**
- Admin can create properties directly

**Features:**
- [ ] "Create Property" button on admin dashboard
- [ ] Same form as agent property creation
- [ ] Properties auto-approved

### 1.6 Contracts Section (Admin)
**Requirements:**
- List all occupancy contracts
- View uploaded contract documents

**Files to Modify:**
- `lib/features/admin/screens/admin_contracts_screen.dart` (EXISTS)
- `lib/features/admin/screens/admin_contract_detail_screen.dart` (EXISTS)

**Features:**
- [ ] Contract list sorted by date
- [ ] Download/view PDF contracts
- [ ] Filter by status

### 1.7 Statistics Dashboard Cards (Admin)
**Requirements:**
- Display counts:
  - Total properties
  - Properties not occupied
  - Active agents
  - Owners
  - Occupied properties
  - Transactions

**Files to Modify:**
- `lib/features/admin/screens/admin_dashboard_screen.dart` (EXISTS - needs enhancement)

**Features:**
- [ ] Add/update stat cards
- [ ] Display all 6 metrics
- [ ] Visual cards with icons

---

## PHASE 2: AGENT DASHBOARD - Complete Implementation

### 2.1 Properties Section
**Requirements:**
- Section for occupied properties
- Section for available (not occupied) properties

**Files to Modify:**
- `lib/features/agent/screens/agent_properties_screen.dart` (EXISTS)
- `lib/features/agent/screens/agent_dashboard_screen.dart` (EXISTS)

**Features:**
- [ ] Tabbed view: Available | Occupied
- [ ] Separate sections with visual distinction
- [ ] Property cards with status badges

### 2.2 Chat Conversations Section (Agent)
**Requirements:**
- Grid layout with chat cards
- Card header: Client name
- Each card = chat with ONE client

**Files to Create:**
- `lib/features/agent/screens/agent_chat_list_screen.dart` (NEW)
- Or enhance `lib/features/chat/screens/chat_list_screen.dart`

**Features:**
- [ ] Grid layout
- [ ] Client name in header
- [ ] Property info in subtitle
- [ ] Click → Open chat detail
- [ ] Filter: All | Active | Closed

### 2.3 Notifications Section (Agent)
**Requirements:**
- Notifications:
  - Chat message from client
  - Property occupancy validation

**Files to Create:**
- `lib/features/agent/screens/agent_notifications_screen.dart` (NEW)

**Features:**
- [ ] Notification list
- [ ] Types: chat_message, occupancy_validated
- [ ] Click → Navigate to content

---

## PHASE 3: OWNER DASHBOARD - Complete Implementation

### 3.1 Properties Section
**Requirements:**
- Section for available properties (not occupied)
- Section for occupied properties
- Click occupied property → View occupant + agent info

**Files to Modify:**
- `lib/features/owner/screens/owner_properties_screen.dart` (EXISTS)
- `lib/features/owner/screens/owner_dashboard_screen.dart` (EXISTS)

**Features:**
- [ ] Tabbed: Available | Occupied
- [ ] Click occupied → Show occupant profile + agent info
- [ ] Click available → View details

### 3.2 Agents Management Section
**Requirements:**
- List agents who created properties for owner
- Click agent → View properties created by that agent

**Files to Create:**
- `lib/features/owner/screens/owner_agents_screen.dart` (NEW)
- `lib/features/owner/screens/owner_agent_properties_screen.dart` (NEW)

**Features:**
- [ ] Agent list with property count
- [ ] Click agent → View all their properties
- [ ] Agent details with photo, name, contact

### 3.3 Occupants Section (Owner)
**Requirements:**
- List all clients occupying owner's properties
- Click occupant → View property they occupy

**Files to Create:**
- `lib/features/owner/screens/owner_occupants_screen.dart` (NEW)

**Features:**
- [ ] Occupant list with property info
- [ ] Click → View occupant profile + property details

### 3.4 Transactions Section (Owner)
**Requirements:**
- View TMoney/Flooz transactions to owner's accounts
- Show client identifying information
- View transaction details

**Files to Create:**
- `lib/features/owner/screens/owner_transactions_screen.dart` (NEW)
- `lib/features/owner/screens/owner_transaction_detail_screen.dart` (NEW)

**Features:**
- [ ] Transaction list with client info
- [ ] Amount, payment method, date, status
- [ ] Click → View full details
- [ ] Client identification (name, phone, etc.)

### 3.5 Chat Conversations Section (Owner)
**Requirements:**
- Grid layout with chat cards
- Card header: Client name (who occupies property)
- Each card = chat with ONE client

**Files to Create:**
- `lib/features/owner/screens/owner_chat_list_screen.dart` (NEW)

**Features:**
- [ ] Grid layout
- [ ] Client name in header
- [ ] Property info in subtitle
- [ ] Click → Open chat detail

### 3.6 Notifications Section (Owner)
**Requirements:**
- Notifications:
  - Chat message from client
  - Property occupancy validation

**Files to Create:**
- `lib/features/owner/screens/owner_notifications_screen.dart` (NEW)

**Features:**
- [ ] Notification list
- [ ] Types: chat_message, occupancy_validated
- [ ] Click → Navigate to content

---

## PHASE 4: CLIENT DASHBOARD - Complete Implementation

### 4.1 Properties Section with Filters
**Requirements:**
- List all available properties (not occupied)
- Search/filter by amenities/structures
- Google Maps location search (5-10km radius)
- Favorites functionality
- Property cards with photo carousel
- Star rating (1-5)
- Chat button with agent

**Files to Modify:**
- `lib/features/client/screens/client_dashboard_screen.dart` (EXISTS)
- `lib/features/search/screens/search_screen.dart` (EXISTS)

**Features:**
- [ ] Property list with filters
- [ ] Amenity filter (WiFi, parking, etc.)
- [ ] Location search with Google Maps
- [ ] Favorites button on each card
- [ ] Auto-scroll photo carousel
- [ ] Star rating display
- [ ] Chat button for agent contact

### 4.2 Favorites Section
**Requirements:**
- Show favorited properties
- Remove when property becomes occupied
- Notify user if favorited property is occupied

**Files to Modify:**
- `lib/features/favorites/screens/favorites_screen.dart` (EXISTS)

**Features:**
- [ ] Favorites list
- [ ] Auto-remove occupied properties
- [ ] Push notification for occupation

### 4.3 Notifications Section (Client)
**Requirements:**
- Notifications:
  - New chat message
  - Occupancy validation completed
  - Favorited property occupied
  - Transaction successful

**Files to Create:**
- `lib/features/client/screens/client_notifications_screen.dart` (NEW)

**Features:**
- [ ] Notification list
- [ ] Types: message, occupancy, favorite_occupied, transaction
- [ ] Click → Navigate to content

### 4.4 Transactions Section (Client)
**Requirements:**
- Perform TMoney/Flooz transactions to property owner
- Auto-generate receipts
- Receipts list (newest to oldest)

**Files to Create:**
- `lib/features/client/screens/client_transactions_screen.dart` (NEW)
- `lib/features/client/screens/client_receipts_screen.dart` (NEW)

**Features:**
- [ ] Transaction form (TMoney/Flooz)
- [ ] Auto-receipt generation
- [ ] Receipts list sorted by date
- [ ] Download/view receipts

### 4.5 Chat Section (Client)
**Requirements:**
- Grid layout with chat cards
- Card header: Agent name + Property details
- After occupancy: Add chats with Agent, Owner, Admin

**Files to Create:**
- `lib/features/client/screens/client_chat_list_screen.dart` (NEW)

**Features:**
- [ ] Grid layout
- [ ] Agent name + property in header
- [ ] Post-occupancy: chats with Agent, Owner, Admin
- [ ] Click → Open chat detail

### 4.6 Help Section (Client)
**Requirements:**
- Direct chat with Admin
- WhatsApp contact button

**Files to Create:**
- `lib/features/client/screens/client_help_screen.dart` (NEW)

**Features:**
- [ ] Chat with Admin button
- [ ] WhatsApp button (opens WhatsApp)
- [ ] Support info

---

## PHASE 5: PROPERTY ENHANCEMENTS

### 5.1 Google Maps Integration
**Requirements:**
- Replace manual coordinates with location picker
- Select location from Google Maps
- Auto-fill address

**Files to Modify:**
- `lib/features/property/screens/create_property_screen.dart`
- `lib/features/property/screens/create_property_stepper_screen.dart`

**Dependencies to Add:**
```yaml
google_maps_flutter: ^2.5.0
geocoding: ^2.1.0
geolocator: ^11.0.0
```

**Features:**
- [ ] Google Maps place picker
- [ ] Search location by name
- [ ] Pin selection
- [ ] Auto-fill address

### 5.2 Owner Matricule Display
**Requirements:**
- Input owner matricule when creating property
- Display on property card
- Client can view owner profile

**Files to Modify:**
- `lib/features/property/screens/create_property_screen.dart`
- `lib/features/property_details/screens/property_details_screen.dart`
- `lib/features/client/screens/client_dashboard_screen.dart`

**Features:**
- [ ] Matricule input field
- [ ] Display on property card
- [ ] View owner profile button

### 5.3 Auto Star Rating System
**Requirements:**
- Calculate 1-5 stars based on:
  - Number of amenities
  - Quality of amenities
  - Property condition
  - Location quality
  - Size

**Files to Create:**
- `lib/core/utils/property_rating_calculator.dart` (NEW)

**Features:**
- [ ] Rating formula based on amenities
- [ ] 1-5 star display
- [ ] Auto-calculate on property creation

**Rating Criteria:**
- 1 star: Basic amenities
- 2 stars: Basic + 1-2 extra
- 3 stars: Basic + 3-4 amenities
- 4 stars: Basic + 5-6 + good condition
- 5 stars: All amenities + excellent + prime location

### 5.4 Property Photo Gallery
**Requirements:**
- Auto-scroll carousel if >1 photo

**Files to Modify:**
- `lib/features/property_details/widgets/property_gallery.dart` (EXISTS)

**Features:**
- [ ] Auto-scroll animation
- [ ] Photo counter
- [ ] Tap full screen

### 5.5 Location-Based Search
**Requirements:**
- Search properties by location name
- Google Maps proximity search (5-10km)

**Files to Modify:**
- `lib/features/search/screens/search_screen.dart` (EXISTS)

**Features:**
- [ ] Location name search
- [ ] Proximity filter (radius)
- [ ] Distance calculation

---

## PHASE 6: REGISTRATION ENHANCEMENTS

### 6.1 Owner Matricule Auto-Generation
**Requirements:**
- Auto-generate matricule for owner registration
- Display on owner profile

**Files to Modify:**
- `lib/features/auth/screens/register_screen.dart`
- `lib/core/services/auth_service.dart`

**Features:**
- [ ] Auto-generate on registration
- [ ] Format: PROP-YYYY-XXXXXX
- [ ] Display on profile

---

## PHASE 7: CONTRACTS & TRANSACTIONS

### 7.1 Occupancy Contract Upload
**Requirements:**
- Upload PDF contract during occupancy validation

**Files to Modify:**
- `lib/features/property/screens/occupancy_screen.dart` (EXISTS)

**Features:**
- [ ] PDF upload field
- [ ] Store contract URL
- [ ] View/download from contract list

### 7.2 Auto-Receipt Generation
**Requirements:**
- Generate PDF receipt after transaction

**Files to Create:**
- `lib/core/utils/receipt_generator.dart` (NEW)

**Features:**
- [ ] PDF receipt generation
- [ ] Transaction details included
- [ ] Downloadable

---

## PHASE 8: BACKEND API ENDPOINTS (Reference)

### 8.1 Required Endpoints

**Users:**
- `GET /admin/users/{userId}/report` - Generate user activity report
- `GET /admin/users/{userId}/activities` - Get user activities

**Activities:**
- `GET /admin/activities` - Get all platform activities
- `GET /admin/activities/types/{type}` - Filter by type

**Properties:**
- `GET /properties/search/location` - Search by location
- `GET /properties/search/nearby` - Get nearby properties

**Conversations:**
- `GET /admin/conversations/search` - Search conversations

**Reports:**
- `GET /reports/user/{userId}` - User activity report PDF
- `GET /receipts/{transactionId}` - Transaction receipt PDF

---

## DEPENDENCIES TO ADD (pubspec.yaml)

```yaml
# PDF Generation
pdf: ^3.10.4
printing: ^5.11.0

# Google Maps
google_maps_flutter: ^2.5.0
geocoding: ^2.1.0
geolocator: ^11.0.0

# Image
image_picker: ^1.0.4
cached_network_image: ^3.3.0

# URL Launcher (WhatsApp)
url_launcher: ^6.2.1

# File Handling
path_provider: ^2.1.1
open_file: ^3.3.2

# Date/Time
intl: ^0.19.0
```

---

## IMPLEMENTATION PRIORITY

### HIGH PRIORITY:
1. Admin user management with profiles and reports
2. Admin activity feed
3. Agent properties by occupancy status
4. Client property search with filters
5. Client favorites
6. Property Google Maps location selection
7. Auto star rating
8. Owner transactions display
9. Owner occupant profiles
10. Owner matricule auto-generation

### MEDIUM PRIORITY:
1. Admin chat search functionality
2. Agent chat list with clients
3. Client chat list with agents
4. Client transactions and receipts
5. Help/WhatsApp section for clients
6. Owner agents management
7. Property photo auto-scroll
8. Admin property creation

### LOW PRIORITY:
1. Real-time notifications
2. Deep linking
3. Advanced analytics
4. Multi-language support
5. Dark mode

---

## FILES TO CREATE/MODIFY SUMMARY

### New Files to Create:
```
lib/features/admin/screens/
  - admin_user_management_screen.dart
  - admin_activity_feed_screen.dart (EXISTS)
  - admin_conversation_search_screen.dart (EXISTS)

lib/features/agent/screens/
  - agent_chat_list_screen.dart
  - agent_notifications_screen.dart

lib/features/client/screens/
  - client_notifications_screen.dart
  - client_transactions_screen.dart
  - client_receipts_screen.dart
  - client_chat_list_screen.dart
  - client_help_screen.dart

lib/features/owner/screens/
  - owner_agents_screen.dart
  - owner_agent_properties_screen.dart
  - owner_occupants_screen.dart
  - owner_transactions_screen.dart
  - owner_transaction_detail_screen.dart
  - owner_chat_list_screen.dart
  - owner_notifications_screen.dart

lib/core/utils/
  - property_rating_calculator.dart
  - receipt_generator.dart
```

### Files to Modify:
```
lib/features/admin/screens/
  - admin_dashboard_screen.dart (add sections)
  - admin_users_screen.dart (add tabs)
  - admin_user_detail_screen.dart (add report button)
  - admin_all_properties_screen.dart (sort by date)

lib/features/agent/screens/
  - agent_dashboard_screen.dart (add sections)
  - agent_properties_screen.dart (add tabs)

lib/features/client/screens/
  - client_dashboard_screen.dart (enhance)
  - client_dashboard_screen.dart (add filters)
  - client_dashboard_screen.dart (add favorites)

lib/features/owner/screens/
  - owner_dashboard_screen.dart (enhance)
  - owner_properties_screen.dart (add tabs)

lib/features/property/screens/
  - create_property_screen.dart (Google Maps, matricule)
  - create_property_stepper_screen.dart (Google Maps)

lib/features/property_details/screens/
  - property_details_screen.dart (owner profile button)

lib/core/services/
  - admin_service.dart (add report methods)
  - auth_service.dart (add matricule)

lib/main.dart (add new routes)
pubspec.yaml (add dependencies)
```

---

## NEXT STEPS

1. **Confirm this plan** - Review and approve
2. **Start implementation** - Phase by phase
3. **Dependencies installation** - Add required packages
4. **Backend coordination** - Ensure API endpoints exist
5. **Testing** - Test each feature after implementation

---

*Document generated for Orizon Immo Mobile Application*

