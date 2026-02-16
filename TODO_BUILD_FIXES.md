# Build Errors Fix Plan

## Summary of Issues Found

### 1. `admin_all_properties_screen.dart` - Major Structural Issues (Critical)
**Problems:**
- Lines 134-137: Orphaned code outside any method (Scaffold closing, Column children)
- Lines 268-310: `_buildPropertiesList` method is incomplete and has wrong code order
- Lines 313-340: `AdminPropertyCard` class is defined INSIDE `_AdminAllPropertiesScreenState` instead of outside
- `context.read<AdminProvider>()` in `initState` - context not available
- `mounted` variable used but never declared

**Fix:**
- Remove orphaned code blocks
- Properly structure `_buildPropertiesList` method
- Move `AdminPropertyCard` class outside of `_AdminAllPropertiesScreenState`
- Fix `initState` using WidgetsBinding.instance.addPostFrameCallback
- Remove `mounted` usage or add proper state mixin

### 2. `create_property_with_owner_screen.dart` - Line 595
**Problem:**
- `initialPosition` parameter doesn't exist in `GoogleMapsPicker`

**Fix:**
- Change `initialPosition` to `initialLocation`

### 3. `receipt.dart` - Lines 61 and 85
**Problem:**
- `propertyLocation` is a required parameter but not provided in factory methods

**Fix:**
- Add `propertyLocation` parameter to factory methods or make it optional

## Files to Edit:
1. `lib/features/admin/screens/admin_all_properties_screen.dart`
2. `lib/features/property/screens/create_property_with_owner_screen.dart`
3. `lib/core/models/receipt.dart`

## Priority:
1. AdminAllPropertiesScreen - Critical (blocks app)
2. CreatePropertyWithOwnerScreen - Medium (maps picker)
3. Receipt - Medium (build error)

