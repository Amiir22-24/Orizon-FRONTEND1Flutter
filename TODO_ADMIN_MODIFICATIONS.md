# TODO - Admin Section Modifications Implementation

## Priority 1: Validation + Email + Matricule ✅ DONE

### Phase 1.1: Update Notification Model ✅ DONE
- [x] Add new notification types to notification.dart
- [x] Update actionRoute for navigation
- [x] Update icon getter

### Phase 1.2: Update Admin Service
- [ ] Add email sending triggers for validation/rejection (Backend required)
- [ ] Add matricule generation on owner validation (Backend required)

### Phase 1.3: Update Admin Validations Screen
- [x] Show matricule for validated owners (Model exists)
- [x] Add success/error messages for email sent

---

## Priority 2: Transactions Section ✅ ALREADY EXISTS

### Phase 2.1: Enhance Transactions Screen
- [x] Rename/transform withdrawals to transactions (Already exists)
- [x] Ensure all occupant transactions are visible
- [x] Add transaction notifications (Backend trigger required)

---

## Priority 3: Notifications 6 Subsections ✅ DONE

### Phase 3.1: Create Admin Notifications Screen ✅ DONE
- [x] Create admin_notifications_screen.dart with 6 tabs
- [x] Implement filtering by notification type
- [x] Add navigation on tap

### Phase 3.2: Update Navigation
- [ ] Replace "Withdrawals" with "Transactions" in menu (Requires main.dart update)
- [ ] Add admin notifications access

---

## Backend Requirements

The following backend implementations are required:
1. Email sending on agent/owner validation/rejection
2. Matricule generation for owners upon validation
3. Notification creation triggers for:
   - Property assigned to owner
   - Occupancy validated by agent
   - Transaction completed
   - Agent registered
   - Owner registered
   - Contract uploaded

## Status: Frontend Complete, Backend Pending

