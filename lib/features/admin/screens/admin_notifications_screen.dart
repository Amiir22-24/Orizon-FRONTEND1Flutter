// lib/features/admin/screens/admin_notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../core/models/notification.dart';
import '../screens/admin_validations_screen.dart';
import '../screens/admin_properties_screen.dart';
import '../screens/admin_contracts_screen.dart';
import '../screens/admin_transactions_screen.dart';

class AdminNotificationsScreen extends StatefulWidget {
  const AdminNotificationsScreen({super.key});

  @override
  State<AdminNotificationsScreen> createState() => _AdminNotificationsScreenState();
}

class _AdminNotificationsScreenState extends State<AdminNotificationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Define the 6 notification categories
  final List<_NotificationCategory> _categories = [
    _NotificationCategory(
      id: 'property',
      title: 'Propriétés',
      icon: Icons.home_work,
      color: const Color(0xFF1E88E5),
      description: 'Propriétés assignées',
    ),
    _NotificationCategory(
      id: 'occupancy',
      title: 'Occupations',
      icon: Icons.verified_user,
      color: const Color(0xFF43A047),
      description: 'Occupations validées',
    ),
    _NotificationCategory(
      id: 'transaction',
      title: 'Transactions',
      icon: Icons.receipt_long,
      color: const Color(0xFFFF9800),
      description: 'Transactions effectuées',
    ),
    _NotificationCategory(
      id: 'agent',
      title: 'Agents',
      icon: Icons.person_add,
      color: const Color(0xFF9C27B0),
      description: 'Nouveaux agents',
    ),
    _NotificationCategory(
      id: 'owner',
      title: 'Propriétaires',
      icon: Icons.account_balance,
      color: const Color(0xFF00BCD4),
      description: 'Nouveaux propriétaires',
    ),
    _NotificationCategory(
      id: 'contract',
      title: 'Contrats',
      icon: Icons.upload_file,
      color: const Color(0xFFE91E63),
      description: 'Contrats uploadés',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length + 1, vsync: this);
    _loadNotifications();
  }

  void _loadNotifications() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().fetchNotifications();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNotifications,
          ),
          Consumer<NotificationProvider>(
            builder: (context, provider, _) {
              if (provider.unreadCount > 0) {
                return TextButton(
                  onPressed: () => provider.markAllAsRead(),
                  child: const Text(
                    'Tout lu',
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          isScrollable: true,
          tabs: [
            const Tab(text: 'Tout'),
            ..._categories.map((cat) => Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(cat.icon, size: 18),
                  const SizedBox(width: 4),
                  Text(cat.title),
                ],
              ),
            )),
          ],
        ),
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Erreur: ${provider.error}'),
                  ElevatedButton(
                    onPressed: _loadNotifications,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              // All notifications
              _buildNotificationList(provider.notifications),
              // Category-specific notifications
              ..._categories.map((cat) => _buildNotificationList(
                provider.getNotificationsByCategory(cat.id),
              )),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNotificationList(List<NotificationModel> notifications) {
    if (notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Aucune notification',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadNotifications(),
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notification = notifications[index];
          return _AdminNotificationTile(
            notification: notification,
            onTap: () => _handleNotificationTap(notification),
            onMarkAsRead: () => context.read<NotificationProvider>().markAsRead(notification.id),
          );
        },
      ),
    );
  }

  void _handleNotificationTap(NotificationModel notification) {
    // Mark as read
    if (!notification.isRead) {
      context.read<NotificationProvider>().markAsRead(notification.id);
    }

    // Navigate based on notification type
    switch (notification.type) {
      case 'PropertyAssignedToOwner':
        _navigateToPropertyAssignment(notification);
        break;
      case 'OccupancyValidated':
        _navigateToOccupancy(notification);
        break;
      case 'TransactionCompleted':
        _navigateToTransactionDetail(notification);
        break;
      case 'NewAgentRegistration':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AdminValidationsScreen(initialTab: 'agents'),
          ),
        );
        break;
      case 'NewOwnerRegistration':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AdminValidationsScreen(initialTab: 'owners'),
          ),
        );
        break;
      case 'ContractUploaded':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AdminContractsScreen(),
          ),
        );
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(notification.message)),
        );
    }
  }

  void _navigateToPropertyAssignment(NotificationModel notification) {
    final propertyId = notification.data['property_id'];
    if (propertyId != null) {
      // Navigate to properties list - property details will be shown there
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AdminPropertiesScreen(),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(notification.message)),
      );
    }
  }

  void _navigateToOccupancy(NotificationModel notification) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(notification.message)),
    );
  }

  void _navigateToTransactionDetail(NotificationModel notification) {
    // Navigate to transactions screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminTransactionsScreen(),
      ),
    );
  }
}

class _NotificationCategory {
  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final String description;

  _NotificationCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.description,
  });
}

class _AdminNotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  final VoidCallback onMarkAsRead;

  const _AdminNotificationTile({
    required this.notification,
    required this.onTap,
    required this.onMarkAsRead,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: notification.isRead ? 1 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: notification.isRead 
            ? BorderSide.none 
            : BorderSide(color: _getCategoryColor().withValues(alpha: 0.5), width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _getCategoryColor().withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _getIcon(),
                  color: _getCategoryColor(),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.message,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 14, color: Colors.grey[400]),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('dd/MM/yyyy HH:mm').format(notification.createdAt),
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 11,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getCategoryColor().withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            notification.typeDisplayTitle,
                            style: TextStyle(
                              color: _getCategoryColor(),
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Additional data for transaction notifications
                    if (notification.type == 'TransactionCompleted' && notification.data.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _buildTransactionInfo(),
                    ],
                    // Additional data for property assignment
                    if (notification.type == 'PropertyAssignedToOwner' && notification.data.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _buildPropertyAssignmentInfo(),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionInfo() {
    final amount = notification.data['amount'];
    final paymentMethod = notification.data['payment_method'];
    final senderName = notification.data['sender_name'];

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (amount != null)
            _buildInfoRow('Montant', '$amount XOF'),
          if (paymentMethod != null)
            _buildInfoRow('Mode de paiement', paymentMethod),
          if (senderName != null)
            _buildInfoRow('Émetteur', senderName),
        ],
      ),
    );
  }

  Widget _buildPropertyAssignmentInfo() {
    final propertyTitle = notification.data['property_title'];
    final agentName = notification.data['agent_name'];
    final ownerName = notification.data['owner_name'];

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (propertyTitle != null)
            _buildInfoRow('Propriété', propertyTitle),
          if (agentName != null)
            _buildInfoRow('Agent', agentName),
          if (ownerName != null)
            _buildInfoRow('Propriétaire', ownerName),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[800],
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIcon() {
    switch (notification.type) {
      case 'PropertyAssignedToOwner':
        return Icons.home_work;
      case 'OccupancyValidated':
        return Icons.verified_user;
      case 'TransactionCompleted':
        return Icons.receipt_long;
      case 'NewAgentRegistration':
        return Icons.person_add;
      case 'NewOwnerRegistration':
        return Icons.account_balance;
      case 'ContractUploaded':
        return Icons.upload_file;
      default:
        return Icons.notifications;
    }
  }

  Color _getCategoryColor() {
    switch (notification.category) {
      case 'property':
        return const Color(0xFF1E88E5);
      case 'occupancy':
        return const Color(0xFF43A047);
      case 'transaction':
        return const Color(0xFFFF9800);
      case 'agent':
        return const Color(0xFF9C27B0);
      case 'owner':
        return const Color(0xFF00BCD4);
      case 'contract':
        return const Color(0xFFE91E63);
      default:
        return Colors.grey;
    }
  }
}

