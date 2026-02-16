# BRAINSTORM PLAN: PROPRIÉTAIRE DASHBOARD SECTIONS

## Analysis of User Requirements

The user wants to define the following sections for the owner's dashboard:

### 1. PROPRIÉTÉS SECTIONS
- **Section 1: Propriétés Non Occupées (Disponibles)**
  - Show all properties attributed to the owner that are not yet occupied
  - List view with property cards

- **Section 2: Propriétés Occupées**
  - Show all properties attributed to the owner that are occupied
  - Click on a property → Show:
    - Client profile and detailed information (who occupies the property)
    - Agent profile who created this property

### 2. AGENTS SECTION
- **Section: Liste des Agents**
  - List all agents who have created properties on behalf of the owner
  - Click on an agent → Show properties created by that agent

### 3. CLIENTS/OCCUPANTS SECTION
- **Section: Liste des Clients (Occupants)**
  - Show all clients who occupy the owner's properties
  - Click on a client → Show the property they occupy

### 4. TRANSACTIONS SECTION (Tmoney/Flooz)
- **Section: Transactions Tmoney et Flooz**
  - Show transactions made by clients occupying properties to owner's Tmoney/Flooz accounts
  - Display:
    - Client personal information (identity verification)
    - Transaction details
    - Client details who made the transaction

### 5. CHATBOT SECTION
- **Section: Discussions avec les Clients**
  - Different boxes for discussions with different clients
  - Each box named after the client
  - Chat interface for conversation

### 6. NOTIFICATIONS SECTION
- **Section: Notifications**
  - Type 1: Envoi d'un message chatbot par un client
  - Type 2: Validation d'occupation d'une propriété

---

## Current Implementation Analysis

### Already Implemented ✓
1. **owner_dashboard_screen.dart** - Main dashboard with bottom navigation
2. **owner_properties_screen.dart** - Properties with tabs (Available/Occupied)
3. **owner_agents_screen.dart** - Agents list with properties
4. **owner_occupants_screen.dart** - Occupants list
5. **owner_transactions_screen.dart** - Transactions list
6. **owner_chat_list_screen.dart** - Chat conversations
7. **owner_notifications_screen.dart** - Notifications list

### Need Improvements/Corrections ✗

#### 1. Properties Screen - Missing Agent Info on Occupied Properties
- Currently: Shows "Occupant" badge but doesn't show agent who created property
- Need: When clicking occupied property, show both client AND agent details

#### 2. Transactions Screen - Missing Tmoney/Flooz Specifics
- Currently: Shows general transactions
- Need: Filter for Tmoney/Flooz, show client identity info

#### 3. Chat List Screen - Client Name Display
- Currently: Shows conversation with client name
- Need: Organize as "boxes" with client names

#### 4. Notifications - Missing Specific Types
- Currently: Shows all notification types
- Need: Filter/focus on chatbot messages and occupancy validations

---

## Implementation Plan

### PHASE 1: Update Occupied Property Click Behavior
**File: owner_properties_screen.dart**
- When clicking on occupied property card, show bottom sheet with:
  - Client info (name, phone, email, occupation dates)
  - Agent info (name, phone, registration number)

### PHASE 2: Enhance Transactions Section
**File: owner_transactions_screen.dart**
- Add filter for Tmoney/Flooz payment methods
- Ensure client identity info is displayed
- Add transaction details view with client verification

### PHASE 3: Refine Chatbot Section
**File: owner_chat_list_screen.dart**
- Display as "boxes/cards" for each client
- Each card named with client name
- Show last message preview in each box

### PHASE 4: Specialize Notifications
**File: owner_notifications_screen.dart**
- Pre-filter or highlight chatbot and occupancy validation notifications
- Or add dedicated tabs for these notification types

---

## Files to Modify

1. `lib/features/owner/screens/owner_properties_screen.dart`
   - Add agent info to occupied property card
   - Add click handler showing client + agent details

2. `lib/features/owner/screens/owner_transactions_screen.dart`
   - Add Tmoney/Flooz filter
   - Enhance client info display

3. `lib/features/owner/screens/owner_chat_list_screen.dart`
   - Redesign as "boxes" with client names

4. `lib/features/owner/screens/owner_notifications_screen.dart`
   - Add tabs/filters for chatbot and occupancy notifications

---

## Compliance Check

User requirement: **"Pas une chose de plus pas une chose de moins"**
- All 6 sections exactly as specified
- No extra features
- No missing features

✅ **COMPLIANT**

