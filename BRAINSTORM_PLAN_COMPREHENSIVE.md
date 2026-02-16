# BRAINSTORM PLAN - Comprehensive Feature Implementation

## Overview
This plan addresses the following requirements:
1. Remove property validation - show all properties to all users
2. Add "Consulter" button with chat functionality
3. Admin chat monitoring with notifications
4. "Occupé" button with contract upload
5. User Dashboard with multiple sections
6. Owner Dashboard with transaction tracking
7. UI/UX improvements

---

## Phase 1: Property Display & Validation Removal

### 1.1 Backend API Changes (Server-side)
**File**: Backend API
**Changes**:
- Modify `/properties` endpoint to return all properties without status validation
- Remove `status=validated` filter from public endpoints
- Add `is_occupied` field to property model
- Create new endpoint for occupied properties filtering

### 1.2 Property Model Updates
**File**: `lib/core/models/property.dart`
**Changes**:
```dart
// Add new fields
final bool isOccupied;
final int? occupiedByUserId;
final DateTime? occupiedAt;
final String? contractUrl;
```

### 1.3 Property Service Updates
**File**: `lib/core/services/property_service.dart`
**Changes**:
- Update `getProperties()` to include all validated AND pending properties
- Add `getOccupiedProperties()` method
- Add `markPropertyAsOccupied()` method

---

## Phase 2: "Consulter" Button & Chat System

### 2.1 Property Card Updates
**File**: `lib/features/home/widgets/property_card.dart`
**Changes**:
- Add "Consulter" button alongside existing UI
- Button opens chat with property creator
- Visual distinction for agents/owners

### 2.2 Property Details Updates
**File**: `lib/features/property_details/screens/property_details_screen.dart`
**Changes**:
- Add "Consulter" button in bottom sheet
- Replace/modify WhatsApp button functionality
- Open persistent chat conversation

### 2.3 Chat Service Updates
**File**: `lib/core/services/chat_service.dart`
**Changes**:
- Add `startChatWithCreator()` method
- Ensure chat persistence (conversations visible on re-entry)
- Track property creator in conversation

### 2.4 Chat Provider Updates
**File**: `lib/core/providers/chat_provider.dart`
**Changes**:
- Add `startChatWithPropertyCreator()` method
- Add `getConversationWithCreator()` method

---

## Phase 3: Admin Chat Monitoring & Notifications

### 3.1 Chat Service Admin Methods
**File**: `lib/core/services/chat_service.dart`
**Changes**:
- Already has `getAllConversationsForAdmin()` - verify it's working
- Add method to get all messages across all conversations

### 3.2 Notification Service Updates
**File**: `lib/core/services/notification_service.dart`
**Changes**:
- Add `sendAdminChatNotification()` method
- Add `getChatNotifications()` method

### 3.3 Chat Detail Screen Admin Features
**File**: `lib/features/chat/screens/chat_detail_screen.dart`
**Changes**:
- Admin can view ALL conversations
- Admin receives notification for each message
- Admin can monitor but not participate (or participate if required)

### 3.4 Admin Dashboard Chat Section
**File**: `lib/features/admin/screens/admin_dashboard_screen.dart`
**Changes**:
- Add "Conversations" section showing all active chats
- Show notification badge for new messages
- Quick access to all conversations

---

## Phase 4: "Occupé" Button & Contract Management

### 4.1 Contract Model Updates
**File**: `lib/core/models/contract.dart`
**Changes**:
- Add contract type for "Occupation Contract"
- Add fields for PDF upload, signatures, dates

### 4.2 Contract Service Updates
**File**: `lib/core/services/contract_service.dart`
**Changes**:
- Add `createOccupationContract()` method
- Add `uploadContractPdf()` method
- Add `getPropertyContracts()` method

### 4.3 Property Provider Updates
**File**: `lib/core/providers/property_provider.dart`
**Changes**:
- Add `markPropertyAsOccupied()` method
- Add `uploadOccupationContract()` method

### 4.4 Property Details - Occupé Button
**File**: `lib/features/property_details/screens/property_details_screen.dart`
**Changes**:
- Add "Occupé" button (replaces or adds to Consulter)
- Show contract upload dialog when clicked
- Process flow: Occupé → Upload Contract → Complete Occupation

---

## Phase 5: User Dashboard (After Occupation)

### 5.1 Create User Dashboard Screen
**File**: `lib/features/user/screens/user_dashboard_screen.dart`
**Sections**:
1. **Payment Section**
   - Fedapay integration
   - Tmoney payment option
   - Flooz payment option
   - Payment history

2. **Admin Chat Section**
   - Direct chat with admin
   - Personal conversation with admin

3. **Receipts Section**
   - Download receipts after payment
   - View payment history
   - Generate proof of payment

4. **Payment Tracking**
   - Track all payments
   - Payment status (pending, completed, failed)
   - Payment dates and amounts

5. **Owner Chat Section**
   - Chat with property owner
   - Post-occupation communication

6. **Agent Chat Section**
   - Chat with agent who posted property
   - Pre-occupation discussions

### 5.2 Navigation to Dashboard
**Files**: `lib/main.dart`, property flow screens
**Changes**:
- Add route `/user/dashboard`
- Redirect to dashboard after occupation completion

---

## Phase 6: Owner Dashboard

### 6.1 Create/Update Owner Dashboard Screen
**File**: `lib/features/owner/screens/owner_dashboard_screen.dart`
**Sections**:

1. **Transaction Verification Section**
   - View all transactions to account
   - Tenant/user information for each transaction
   - Transaction dates and amounts
   - Payment method (Tmoney, Flooz)

2. **Transaction Notifications**
   - Real-time notifications after each transaction
   - Notification preferences

3. **Agents Management**
   - List of agents who posted properties
   - Agent performance
   - Agent contact

4. **Occupied Properties**
   - List of users who occupied properties
   - Occupancy dates
   - Contract access

5. **All Properties**
   - Properties created by owner
   - Properties posted by agents
   - Property status (available, occupied)

### 6.2 Owner Service Updates
**File**: `lib/core/services/owner_service.dart`
**Changes**:
- Add `getTransactions()` method
- Add `getOccupants()` method
- Add `getPropertyAgents()` method

### 6.3 Owner Provider Updates
**File**: `lib/core/providers/owner_provider.dart`
**Changes**:
- Add transactions, occupants, agents to dashboard
- Add notification handling

---

## Phase 7: UI/UX Improvements

### 7.1 Theme Updates
**File**: `lib/app/theme.dart`
**Changes**:
- Consistent color scheme across all screens
- Modern card designs
- Improved typography
- Better spacing and layouts

### 7.2 Property Card Redesign
**File**: `lib/features/home/widgets/property_card.dart`
**Changes**:
- Modern card design
- "Consulter" button integration
- Status badges (Occupé, Available)
- Better image handling

### 7.3 Dashboard Cards
- Consistent dashboard card design
- Grid layouts
- Statistics displays
- Quick action buttons

---

## Implementation Order (Priority)

1. **Phase 1** - Property Display (Foundation)
2. **Phase 2** - Consulter Button & Chat (Core Feature)
3. **Phase 3** - Admin Monitoring (Security)
4. **Phase 4** - Occupé Button (Business Logic)
5. **Phase 5** - User Dashboard (UX)
6. **Phase 6** - Owner Dashboard (Owner Experience)
7. **Phase 7** - UI/UX Polish (Design)

---

## File Changes Summary

### New Files to Create:
1. `lib/features/user/screens/user_dashboard_screen.dart`
2. `lib/features/contract/screens/contract_upload_screen.dart`
3. `lib/features/payment/screens/payment_screen.dart`
4. `lib/features/receipt/screens/receipt_screen.dart`

### Files to Modify:
1. `lib/core/models/property.dart` - Add occupation fields
2. `lib/core/services/property_service.dart` - Add occupation methods
3. `lib/core/providers/property_provider.dart` - Add occupation methods
4. `lib/core/services/chat_service.dart` - Add creator chat methods
5. `lib/core/providers/chat_provider.dart` - Add creator chat methods
6. `lib/features/home/widgets/property_card.dart` - Add Consulter button
7. `lib/features/property_details/screens/property_details_screen.dart` - Add Consulter & Occupé
8. `lib/features/admin/screens/admin_dashboard_screen.dart` - Add chat monitoring
9. `lib/features/chat/screens/chat_detail_screen.dart` - Admin features
10. `lib/features/chat/screens/chat_list_screen.dart` - Admin view all
11. `lib/features/owner/screens/owner_dashboard_screen.dart` - New owner dashboard
12. `lib/core/services/owner_service.dart` - Add transaction methods
13. `lib/core/providers/owner_provider.dart` - Add transaction handling
14. `lib/app/theme.dart` - Design improvements
15. `lib/main.dart` - Add new routes

### Backend API Endpoints Needed:
1. `GET /properties/all` - Get all properties (no validation filter)
2. `POST /properties/{id}/occupy` - Mark property as occupied
3. `POST /contracts/occupation` - Create occupation contract
4. `POST /contracts/{id}/upload-pdf` - Upload contract PDF
5. `GET /owner/transactions` - Get owner transactions
6. `GET /owner/occupants` - Get property occupants
7. `GET /owner/agents` - Get agents for owner properties
8. `POST /notifications/chat` - Send admin chat notification

---

## Testing Checklist

- [ ] All properties visible without validation
- [ ] Consulter button opens chat with creator
- [ ] Chat persists across sessions
- [ ] Admin can see all conversations
- [ ] Admin receives notifications for new messages
- [ ] Occupé button works with contract upload
- [ ] Property hides from other users after occupation
- [ ] User dashboard shows all required sections
- [ ] Owner dashboard shows transactions and agents
- [ ] Design is consistent across all screens

