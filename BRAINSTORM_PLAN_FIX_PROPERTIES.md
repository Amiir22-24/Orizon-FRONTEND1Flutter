# BRAINSTORM PLAN: Fix Properties Not Visible to Regular Users

## Problem Analysis
Regular users cannot see properties validated by the admin on the home screen.

## Current Implementation Review

### 1. `property_service.dart` - `getProperties()` method
- Uses endpoint `/properties` with hardcoded `status: 'validated'` parameter
- Has debug print statements suggesting ongoing debugging
- Response parsing looks correct but may be failing silently

### 2. `property_provider.dart` - `fetchProperties()` method
- Always passes `status: 'validated'` to the service
- Filters out non-validated properties before showing

### 3. `home_screen.dart` - `HomeScreen`
- Calls `fetchProperties()` and `fetchFeaturedProperties()` on init
- Displays properties from provider

## Root Causes Identified

### 1. Backend API Issue
- The endpoint `/properties` with `status=validated` parameter might not be implemented correctly on the backend
- The backend might be filtering out ALL properties for non-admin users regardless of status

### 2. Hardcoded Status Parameter
- The code hardcodes `status: 'validated'` but this may not work with the backend API
- The backend might expect a different endpoint or parameter name

### 3. Silent Failures
- The code catches exceptions and returns empty list without logging detailed error info
- Debug logs are present but may not be visible in production

## Proposed Solution Plan

### Phase 1: Fix the Property Service API Call
1. **Modify `lib/core/services/property_service.dart`**:
   - Remove hardcoded `status: 'validated'` parameter
   - Try endpoint `/properties/validated` which should return validated properties for all users
   - Add comprehensive error logging
   - Handle various response formats

### Phase 2: Update Property Provider
2. **Modify `lib/core/providers/property_provider.dart`**:
   - Don't force status parameter if service handles it
   - Add better error state handling

### Phase 3: Add Debugging Support
3. **Add temporary debug logging** to understand what's happening with the API

## Files to Modify
1. `lib/core/services/property_service.dart`
2. `lib/core/providers/property_provider.dart`

## Testing Strategy
1. Test with regular user account
2. Verify properties appear on home screen
3. Check console logs for API responses
4. Verify featured properties also work

## Implementation Steps

### Step 1: Update `property_service.dart`
- Change endpoint from `/properties` to `/properties/validated`
- Remove hardcoded status parameter
- Add better error handling

### Step 2: Update `property_provider.dart`
- Remove status parameter from getProperties call
- Keep existing filtering logic as backup

### Step 3: Test the changes

