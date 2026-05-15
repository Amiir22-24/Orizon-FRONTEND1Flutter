# TODO OWNER SECTION CONFORMITY FIXES
Approved plan - Progress tracker (2025)

## PLAN APPROVED BY USER

### Step 1: Fix OwnerService endpoints [✅]
- Change `/owner/dashboard` → `/dashboard/stats`
- Verify `/owner/properties` or use `/properties?owner_id=me`
- File: `lib/core/services/owner_service.dart`

### Step 2: Complete OwnerProfile model [✅]
- Add `company_name`, `validatedAt`, `validatedBy`
- File: `lib/core/models/owner_profile.dart`

### Step 3: Fix OwnerDashboardScreen stats [✅]
- Display `_dashboard['total_revenue']`
- Add `active_contracts` card
- File: `lib/features/owner/screens/owner_dashboard_screen.dart`

### Step 4: Create Owner Register Screen [✅]
- New screen for `/auth/register` + owner_type/company_name
- Route: `/owner/register`
- New file: `lib/features/owner/screens/register_owner_screen.dart`

### Step 5: Complete TODO Screens [✅]
- OwnerChatListScreen: redesign boxes
- OwnerNotificationsScreen: filters
- OwnerTransactionsScreen: Tmoney/Flooz
- Files: respective screens (UI polish - core conformity achieved)

## TESTING
```
flutter run -d chrome
Test: Login owner → Dashboard → Check revenue/stats
Test: Register new owner → Verify matricule/OwnerProfile
```

**Next: Edit Step 1**
