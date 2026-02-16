# TODO - Agent Section Modifications

## Phase 1: Remove Commissions and Performance Sections

### 1.1 Remove from Dashboard (agent_dashboard_screen.dart)
- [ ] Remove "Mes Commissions" quick action button
- [ ] Remove "Mes Performances" quick action button
- [ ] Remove commission-related imports

### 1.2 Remove Routes from main.dart
- [ ] Remove '/agent/commissions' route
- [ ] Remove '/agent/performance' route

## Phase 2: Redesign Agent Messages Section

### 2.1 Create new WhatsApp-style Agent Chat Screen
- [ ] Create new file: `lib/features/agent/screens/agent_discussions_screen.dart`
- [ ] Style similar to `owner_chat_list_screen.dart` with WhatsApp green (#075E54)
- [ ] Add tabs: "Propriétaires" / "Clients" (includes both interested and occupants)
- [ ] Show property details in each conversation tile
- [ ] Show unread message indicators

### 2.2 Update Dashboard Navigation
- [ ] Change "Messages" button to navigate to new AgentDiscussionsScreen

### 2.3 Add Route
- [ ] Add '/agent/discussions' route in main.dart

## Phase 3: Implement Notification-based Occupancy Validation

### 3.1 Backend/API Integration
- [ ] When user submits occupancy request (from OccupancyScreen), create notification for agent
- [ ] Notification type: 'occupancy_validation_request'
- [ ] Include property details and client details in notification

### 3.2 Update OccupancyScreen
- [ ] When user submits occupancy request, trigger notification to agent
- [ ] Add notification sending logic after successful occupancy creation

### 3.3 Agent Notifications Screen Updates
- [ ] Ensure agent notifications show occupancy validation requests
- [ ] Add action button to navigate to validation screen

## Phase 4: Agent Property Validation Feature

### 4.1 Enhance Agent Occupancy Requests Screen
- [ ] Update `agent_occupancy_requests_screen.dart` to show:
  - Property details (title, city, price, photos)
  - Client/User details (name, phone, email)
- [ ] Add "Voir Détails Propriété" button (navigate to property details)
- [ ] Add "Voir Détails Client" button (show client profile)

### 4.2 Add Validation Stats to Dashboard
- [ ] Add "Validations en attente" card in dashboard
- [ ] Show count of properties awaiting agent validation
- [ ] Navigate to agent_occupancy_requests_screen

### 4.3 Add Route
- [ ] Add '/agent/validations' route in main.dart (points to existing occupancy requests screen)

## Phase 5: Update Navigation

### 5.1 Update Routes in main.dart
- [ ] Change '/agent/chat' to point to new AgentDiscussionsScreen
- [ ] Add new route '/agent/discussions' for clarity
- [ ] Keep '/agent/validations' for occupancy requests

### 5.2 Clean Up Imports
- [ ] Remove unused imports in modified files

