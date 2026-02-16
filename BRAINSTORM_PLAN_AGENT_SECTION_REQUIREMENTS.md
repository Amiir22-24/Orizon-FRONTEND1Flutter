# 📋 BRAINSTORM PLAN - Agent Section Implementation

## User Requirements Analysis

The user wants an agent section with **exactly** these three parts:

### 1. **PROPERTIES SECTION**
- ✅ **Section 1: Properties that have been occupied** (isOccupied = true)
- ✅ **Section 2: Properties that have NOT been occupied** (isOccupied = false)
- **Status**: ALREADY IMPLEMENTED in `AgentPropertiesScreen` with TabBar

### 2. **CHATBOT SECTION**
- Dedicated section with different chat cases for discussions with clients
- Two categories of clients:
  - **Interested Clients** (clients interested in properties)
  - **Occupied Clients** (clients who have occupied properties)
- Each chat case must display the **client's name**

### 3. **NOTIFICATIONS SECTION**
- Notification for: **"Chatbot message sent by a client"**
- Notification for: **"Validation of property occupancy"**

---

## Information Gathered

### Current Implementation Status:

| Feature | Status | File |
|---------|--------|------|
| Properties - Available vs Occupied | ✅ Done | `agent_properties_screen.dart` |
| Chat List | ✅ Exists | `agent_chat_list_screen.dart` |
| Notifications | ✅ Exists | `agent_notifications_screen.dart` |

### What Needs to be Changed:

1. **Agent Properties Screen**: Already correct (2 tabs - Available/Occupied) ✅
2. **Agent Chat List Screen**: Needs restructuring to show "Interested" vs "Occupied" client chats
3. **Agent Notifications Screen**: Needs specific notification types for occupancy validation

---

## Plan: CHANGES ONLY

### PHASE 1: Update Agent Chat List Screen
**File:** `lib/features/agent/screens/agent_chat_list_screen.dart`

**Changes:**
1. Replace existing filter with **TabBar** with 2 tabs:
   - **Tab 1: "Intéressés"** (Interested clients - clients who sent messages but didn't occupy)
   - **Tab 2: "Occupés"** (Occupied clients - clients who occupied properties)

2. Add logic to categorize conversations:
   - **Interested**: Clients with active conversations about properties NOT yet occupied
   - **Occupied**: Clients who have occupied properties (via occupancy contract)

3. Each chat card displays client name (already done ✅)

### PHASE 2: Update Agent Notifications Screen  
**File:** `lib/features/agent/screens/agent_notifications_screen.dart`

**Changes:**
1. Add specific filter/type for **"Occupancy Validation"** notifications
2. Ensure notifications for chatbot messages from clients are properly categorized

### PHASE 3: Verify Agent Properties Screen
**File:** `lib/features/agent/screens/agent_properties_screen.dart`

**Status:** Already correct with 2 tabs:
- "Disponibles" (Available - NOT occupied)
- "Occupées" (Occupied)

---

## Implementation Details

### Chat List Restructuring:

```dart
// TabBar with 2 tabs
TabBar(
  tabs: [
    Tab(text: 'Intéressés', icon: Icon(Icons.chat_bubble_outline)),
    Tab(text: 'Occupés', icon: Icon(Icons.home)),
  ],
)

// Logic:
// - "Intéressés": conversations where client hasn't occupied any property
// - "Occupied": conversations where client HAS occupied a property
```

### Notification Types:

```dart
// New/Updated notification types in notification_model.dart
case 'occupancy_validated':
  return (Icons.home, Colors.green);  // Property occupancy validated
case 'client_message':
  return (Icons.chat, Colors.blue);   // Chatbot message from client
```

---

## Files to Modify:

1. `lib/features/agent/screens/agent_chat_list_screen.dart` - Add TabBar for Interested/Occupied
2. `lib/features/agent/screens/agent_notifications_screen.dart` - Add occupancy validation type
3. `lib/core/models/notification.dart` - Add new notification types (if needed)

---

## NO CHANGES NEEDED TO:

- `agent_properties_screen.dart` - Already correct
- `agent_dashboard_screen.dart` - Already links to correct screens
- `main.dart` - Routes already exist

---

## Follow-up Steps:

1. Modify `agent_chat_list_screen.dart` with TabBar for Interested/Occupied categorization
2. Update `agent_notifications_screen.dart` for specific notification types
3. Test the complete flow

