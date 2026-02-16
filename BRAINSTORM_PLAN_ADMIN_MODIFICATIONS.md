# BRAINSTORM PLAN: Admin Section Modifications - Comprehensive

## User Requirements Analysis

### 1. VALIDATION FUNCTIONALITY (Keep existing + Enhance)

**Current State:**
- Admin can validate/reject agents and owners before they can login
- admin_validations_screen.dart exists with agent and owner validation

**Requirements:**
- ✅ Keep agent validation by admin before login
- ✅ Keep owner validation by admin before login
- ✅ Admin can accept or reject agent/owner registration
- ✅ If rejected: send rejection email to agent/owner
- ✅ If validated: send validation email to agent/owner
- ✅ For Owner: Generate unique matricule sent via email
- ✅ Display matricule in owner's profile

---

### 2. TRANSACTIONS SECTION (Transform Withdrawals → Transactions)

**Current State:**
- admin_withdrawals_screen.dart exists (for withdrawal management)
- admin_transactions_screen.dart exists (for transaction monitoring)

**Requirements:**
- ✅ Transform/rename "Withdrawals" to "Transactions" in navigation
- ✅ Follow all transactions made by each occupant
- ✅ Admin receives notifications for each transaction
- ✅ Click notification → navigate to transaction detail with all details

---

### 3. NOTIFICATIONS - 6 SUBSECTIONS

**Requirements:**

| # | Notification Type | Trigger | Click Action |
|---|------------------|---------|--------------|
| 1 | Property assigned to owner | Agent creates property with owner | Navigate to property details + agent info + owner info |
| 2 | Occupation validated by Agent | Agent validates occupancy | Show occupancy details |
| 3 | Transaction by occupant | Occupant makes payment | Navigate to transaction detail (date, sender info, price, payment method) |
| 4 | Agent registered | New agent registration | Navigate to AdminValidationsScreen with initialTab='agents' |
| 5 | Owner registered | New owner registration | Navigate to AdminValidationsScreen with initialTab='owners' |
| 6 | Contract uploaded by interested | Contract uploaded | Navigate to contracts screen showing the specific contract |

---

## Implementation Plan

### PHASE 1: Backend Updates (PHP)

1. **Update AuthController.php:**
   - Modify validateAgent/validateOwner to send emails
   - Add matricule generation for owners
   - Update notification creation on validation/rejection

2. **Update AdminController.php:**
   - Add transaction notification triggers
   - Add property assignment notifications
   - Add occupancy validation notifications
   - Add contract upload notifications

3. **Update api_routes.php:**
   - Add new notification types endpoints

---

### PHASE 2: Frontend Models Updates

1. **notification.dart:**
   - Add new notification types:
     - `PropertyAssignedToOwner`
     - `OccupancyValidated`
     - `AgentRegistered`
     - `OwnerRegistered`
     - `ContractUploaded`
     - `TransactionCompleted` (for admin)
   - Update `actionRoute` getter for navigation
   - Update `icon` getter for icons

2. **owner.dart:**
   - Ensure matricule field exists and is used

---

### PHASE 3: Services Updates

1. **notification_service.dart:**
   - Add methods for admin-specific notifications
   - Add notification type filtering

2. **admin_service.dart:**
   - Add matricule generation trigger on owner validation
   - Add email sending trigger methods

---

### PHASE 4: Admin Screens Updates

1. **admin_validations_screen.dart:**
   - Add email sending functionality on validate/reject
   - Add matricule display for validated owners
   - Support initialTab parameter for navigation from notifications

2. **admin_transactions_screen.dart:**
   - Enhance to show all transactions by occupants
   - Add notification for each new transaction
   - Add detailed transaction view with all info

3. **notifications_screen.dart (Admin version):**
   - Create admin-specific notification screen
   - Organize into 6 subsections with tabs/filter
   - Implement navigation to appropriate screens on tap

---

### PHASE 5: Navigation Updates

1. **Update main navigation:**
   - Replace "Withdrawals" with "Transactions"
   - Add notification access for admin

2. **Add deep linking:**
   - notification → AdminValidationsScreen(initialTab='agents')
   - notification → AdminValidationsScreen(initialTab='owners')
   - notification → AdminTransactionDetailScreen
   - notification → Contracts screen with specific contract

---

## Files to Modify

### Core Models:
- `lib/core/models/notification.dart` - Add new notification types

### Services:
- `lib/core/services/notification_service.dart` - Add admin notification methods
- `lib/core/services/admin_service.dart` - Add email/matricule triggers

### Providers:
- `lib/core/providers/notification_provider.dart` - Add notification filtering

### Screens:
- `lib/features/admin/screens/admin_validations_screen.dart` - Add email/matricule
- `lib/features/admin/screens/admin_notifications_screen.dart` - Create/enhance for 6 sections
- `lib/features/notifications/screens/notifications_screen.dart` - Enhance navigation

### Navigation:
- `lib/main.dart` - Update admin navigation menu

---

## New Files to Create

1. `lib/features/admin/screens/admin_notifications_screen.dart` - Admin notification center with 6 subsections

---

## Implementation Priority

1. **Priority 1 (Critical):**
   - Email notifications on validation/rejection
   - Matricule generation for owners
   - Display matricule in owner profile

2. **Priority 2 (Important):**
   - Transaction section enhancement
   - Admin notification for transactions

3. **Priority 3 (Important):**
   - 6 notification subsections
   - Navigation from notifications

---

## Notes

- The backend PHP code needs to be updated to trigger notifications
- Email sending requires backend implementation
- Matricule format: Need to define format (e.g., "PROP-YYYYMMDD-XXXX")
- Transaction notifications require payment processing integration

