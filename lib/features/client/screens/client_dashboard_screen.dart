// lib/features/client/screens/client_dashboard_screen.dart
//
// COMPLETE CLIENT DASHBOARD REPLACEMENT
// Navigation: Drawer-based with 8 menu items
// Sections:
// 1. Propriétés (all unoccupied)
// 2. Mes Favoris (non-occupied favorites)
// 3. Notifications (specific types)
// 4. Transactions (payment to owner + auto-receipt)
// 5. Reçus (receipt list)
// 6. Discussions (agent chats with property details)
// 7. Aide (admin chat + WhatsApp)
// 8. Mon Occupation (post-validation chat)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/contract_provider.dart';
import '../../../core/providers/notification_provider.dart';
import 'client_available_properties_screen.dart';
import 'client_favorites_screen.dart';
import 'client_notifications_screen.dart';
import 'client_transactions_screen.dart';
import 'client_receipts_screen.dart';
import 'client_discussions_screen.dart';
import 'client_help_screen.dart';
import 'client_occupancy_chat_screen.dart';
import 'client_occupied_properties_screen.dart';

class ClientDashboardScreen extends StatefulWidget {
  const ClientDashboardScreen({super.key});

  @override
  State<ClientDashboardScreen> createState() => _ClientDashboardScreenState();
}

class _ClientDashboardScreenState extends State<ClientDashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _currentSection = 'properties';
  bool _isLoading = true;

  // Menu items configuration
  final List<MenuItem> _menuItems = [
    MenuItem(
      id: 'properties',
      icon: Icons.home_work,
      label: 'Propriétés',
      screen: const ClientAvailablePropertiesScreen(),
    ),
    MenuItem(
      id: 'favorites',
      icon: Icons.favorite,
      label: 'Mes Favoris',
      screen: const ClientFavoritesScreen(),
    ),
    MenuItem(
      id: 'notifications',
      icon: Icons.notifications,
      label: 'Notifications',
      screen: const ClientNotificationsScreen(),
    ),
    MenuItem(
      id: 'transactions',
      icon: Icons.payment,
      label: 'Transactions',
      screen: const ClientTransactionsScreen(),
    ),
    MenuItem(
      id: 'receipts',
      icon: Icons.receipt_long,
      label: 'Reçus',
      screen: const ClientReceiptsScreen(),
    ),
    MenuItem(
      id: 'discussions',
      icon: Icons.chat,
      label: 'Discussions',
      screen: const ClientDiscussionsScreen(),
    ),
    MenuItem(
      id: 'help',
      icon: Icons.help,
      label: 'Aide',
      screen: const ClientHelpScreen(),
    ),
    MenuItem(
      id: 'my_properties',
      icon: Icons.home_work,
      label: 'Mes Propriétés',
      screen: const ClientOccupiedPropertiesScreen(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    
    try {
      // Load initial data needed for dashboard
      final authProvider = context.read<AuthProvider>();
      final contractProvider = context.read<ContractProvider>();
      final notificationProvider = context.read<NotificationProvider>();

      // Fetch notifications count
      await notificationProvider.fetchNotifications();
      
      // Check for active contracts
      await contractProvider.fetchContracts();
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final contractProvider = context.watch<ContractProvider>();
    final notificationProvider = context.watch<NotificationProvider>();

    // Check if user has active occupation
    final hasActiveOccupation = contractProvider.contracts.any(
      (c) => c.tenantBuyerId == authProvider.user?.id && c.status == 'active',
    );

    // Build menu items list
    final menuItems = [..._menuItems];
    if (hasActiveOccupation) {
      menuItems.add(
        MenuItem(
          id: 'occupation_chat',
          icon: Icons.chat_bubble,
          label: 'Messagerie Occupation',
          screen: const ClientOccupancyChatScreen(),
          isOccupation: true,
        ),
      );
    }

    // Get current screen
    final currentMenuItem = _menuItems.firstWhere(
      (item) => item.id == _currentSection,
      orElse: () => _menuItems[0],
    );

    return Scaffold(
      key: _scaffoldKey,
      appBar: _buildAppBar(notificationProvider.unreadCount),
      drawer: _buildDrawer(authProvider, menuItems),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : currentMenuItem.screen,
    );
  }

  PreferredSizeWidget _buildAppBar(int unreadCount) {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('ORIZON'),
          Text(
            _getSectionTitle(),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
          ),
        ],
      ),
      backgroundColor: const Color(0xFF1E88E5),
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      actions: [
        // Notifications bell
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications),
              onPressed: () {
                setState(() => _currentSection = 'notifications');
                _scaffoldKey.currentState?.closeDrawer();
              },
            ),
            if (unreadCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    unreadCount > 9 ? '9+' : '$unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
        // User profile
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: CircleAvatar(
            radius: 16,
            backgroundColor: Colors.white.withValues(alpha: 0.2 * 255),
            child: const Icon(Icons.person, size: 20),
          ),
        ),
      ],
    );
  }

  String _getSectionTitle() {
    switch (_currentSection) {
      case 'properties':
        return 'Propriétés Disponibles';
      case 'favorites':
        return 'Mes Favoris';
      case 'notifications':
        return 'Mes Notifications';
      case 'transactions':
        return 'Mes Transactions';
      case 'receipts':
        return 'Mes Reçus';
      case 'discussions':
        return 'Mes Discussions';
      case 'my_properties':
        return 'Mes Propriétés Occupées';
      case 'occupation_chat':
        return 'Messagerie Occupation';
      default:
        return 'Tableau de Bord';
    }
  }

  Widget _buildDrawer(AuthProvider authProvider, List<MenuItem> menuItems) {
    final user = authProvider.user;

    return Drawer(
      child: Column(
        children: [
          // User header
          _buildDrawerHeader(user),
          
          // Menu items
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: menuItems.length,
              itemBuilder: (context, index) {
                final item = menuItems[index];
                final isSelected = _currentSection == item.id;
                
                return _buildMenuItem(
                  item: item,
                  isSelected: isSelected,
                  onTap: () {
                    setState(() => _currentSection = item.id);
                    _scaffoldKey.currentState?.closeDrawer();
                  },
                );
              },
            ),
          ),
          
          // Divider before logout
          const Divider(),
          
          // Logout button
          _buildLogoutButton(authProvider),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader(user) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1E88E5), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 20,
        bottom: 20,
        left: 16,
        right: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo/Icon
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2 * 255),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(
              Icons.home_work,
              color: Colors.white,
              size: 36,
            ),
          ),
          const SizedBox(height: 12),
          // User name
          Text(
            user != null 
                ? '${user.firstName} ${user.lastName}'.trim()
                : 'Client',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          // User email/phone
          if (user?.email != null)
            Text(
              user!.email!,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8 * 255),
                fontSize: 13,
              ),
            ),
          const SizedBox(height: 8),
          // Role badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2 * 255),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'CLIENT',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required MenuItem item,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(
        item.icon,
        color: isSelected 
            ? const Color(0xFF1E88E5) 
            : Colors.grey[700],
      ),
      title: Text(
        item.label,
        style: TextStyle(
          color: isSelected 
              ? const Color(0xFF1E88E5) 
              : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: item.isOccupation
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1 * 255),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'ACTIF',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
      selected: isSelected,
      selectedTileColor: const Color(0xFF1E88E5).withValues(alpha: 0.1 * 255),
      onTap: onTap,
    );
  }

  Widget _buildLogoutButton(AuthProvider authProvider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _showLogoutDialog(authProvider),
          icon: const Icon(Icons.logout, color: Colors.white),
          label: const Text(
            'Déconnexion',
            style: TextStyle(color: Colors.white),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              authProvider.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
  }
}

// Menu item model class
class MenuItem {
  final String id;
  final IconData icon;
  final String label;
  final Widget screen;
  final bool isOccupation;

  MenuItem({
    required this.id,
    required this.icon,
    required this.label,
    required this.screen,
    this.isOccupation = false,
  });
}

