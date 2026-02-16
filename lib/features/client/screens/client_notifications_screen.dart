// lib/features/client/screens/client_notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../core/models/notification.dart' as notif_model;
import '../../favorites/screens/favorites_screen.dart';
import '../../client/screens/client_transactions_screen.dart';

class ClientNotificationsScreen extends StatefulWidget {
  const ClientNotificationsScreen({super.key});

  @override
  State<ClientNotificationsScreen> createState() => _ClientNotificationsScreenState();
}

class _ClientNotificationsScreenState extends State<ClientNotificationsScreen> {
  String? _selectedType;
  final List<String> _types = [
    'all',
    'message',
    'occupancy',
    'favorite',
    'transaction',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadNotifications();
    });
  }

  Future<void> _loadNotifications() async {
    final notificationProvider = context.read<NotificationProvider>();
    await notificationProvider.fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final notificationProvider = context.watch<NotificationProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Notifications'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          if (notificationProvider.notifications.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.done_all),
              onPressed: _markAllAsRead,
              tooltip: 'Tout marquer comme lu',
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNotifications,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _types.map((type) {
                  final isSelected = _selectedType == type || 
                      (_selectedType == null && type == 'all');
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(_getTypeLabel(type)),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedType = selected ? type : null;
                        });
                      },
                      selectedColor: Theme.of(context).primaryColor,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          
          // Stats
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildStatChip(
                  icon: Icons.notifications,
                  label: 'Total',
                  value: notificationProvider.notifications.length.toString(),
                  color: Colors.blue,
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  icon: Icons.mark_email_unread,
                  label: 'Non lues',
                  value: notificationProvider.unreadCount.toString(),
                  color: Colors.orange,
                ),
              ],
            ),
          ),
          
          // Notifications list
          Expanded(
            child: _buildNotificationsList(notificationProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1 * 255),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3 * 255)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text('$value ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(fontSize: 11, color: color.withValues(alpha: 0.8 * 255))),
        ],
      ),
    );
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'message': return 'Messages';
      case 'occupancy': return 'Occupation';
      case 'favorite': return 'Favoris';
      case 'transaction': return 'Transactions';
      default: return 'Toutes';
    }
  }

  Widget _buildNotificationsList(NotificationProvider notificationProvider) {
    if (notificationProvider.isLoading && notificationProvider.notifications.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    List<notif_model.NotificationModel> filteredNotifications = notificationProvider.notifications;
    
    if (_selectedType != null && _selectedType != 'all') {
      filteredNotifications = notificationProvider.notifications
          .where((n) => n.type == _selectedType)
          .toList();
    }

    if (filteredNotifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.notifications_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Aucune notification',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Group by date
    final groupedNotifications = <String, List<notif_model.NotificationModel>>{};
    for (final notification in filteredNotifications) {
      final dateKey = DateFormat('yyyy-MM-dd').format(notification.createdAt);
      if (!groupedNotifications.containsKey(dateKey)) {
        groupedNotifications[dateKey] = [];
      }
      groupedNotifications[dateKey]!.add(notification);
    }

    return RefreshIndicator(
      onRefresh: _loadNotifications,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: groupedNotifications.length,
        itemBuilder: (context, index) {
          final date = groupedNotifications.keys.elementAt(index);
          final notifications = groupedNotifications[date]!;
          
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _formatDate(date),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
              ),
              ...notifications.map((notification) => ClientNotificationTile(
                notification: notification,
                onTap: () => _handleNotificationTap(notification),
              )),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      
      if (DateFormat('yyyy-MM-dd').format(date) == DateFormat('yyyy-MM-dd').format(now)) {
        return 'Aujourd\'hui';
      }
      
      final yesterday = now.subtract(const Duration(days: 1));
      if (DateFormat('yyyy-MM-dd').format(date) == DateFormat('yyyy-MM-dd').format(yesterday)) {
        return 'Hier';
      }
      
      return DateFormat('EEEE d MMMM yyyy', 'fr').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  void _handleNotificationTap(notif_model.NotificationModel notification) {
    if (!notification.isRead) {
      final notificationProvider = context.read<NotificationProvider>();
      notificationProvider.markAsRead(notification.id);
    }

    switch (notification.type) {
      case 'message':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ouvrir le chat...')),
        );
        break;
      case 'occupancy':
      case 'favorite':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const FavoritesScreen()),
        );
        break;
      case 'transaction':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ClientTransactionsScreen()),
        );
        break;
    }
  }

  void _markAllAsRead() {
    final notificationProvider = context.read<NotificationProvider>();
    notificationProvider.markAllAsRead();
  }
}

class ClientNotificationTile extends StatelessWidget {
  final notif_model.NotificationModel notification;
  final VoidCallback onTap;

  const ClientNotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasUnread = !notification.isRead;
    final iconData = _getIconData();
    final color = _getColor();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: hasUnread
                ? LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.05 * 255),
                      Colors.white,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1 * 255),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(iconData, color: color, size: 24),
              ),
              const SizedBox(width: 12),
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
                              fontSize: 15,
                              fontWeight: hasUnread ? FontWeight.bold : FontWeight.w500,
                            ),
                          ),
                        ),
                        if (hasUnread)
                          Container(
                            width: 10,
                            height: 10,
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
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 12, color: Colors.grey[400]),
                        const SizedBox(width: 4),
                        Text(
                          _formatTime(),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIconData() {
    switch (notification.type) {
      case 'message': return Icons.chat;
      case 'occupancy': return Icons.home;
      case 'favorite': return Icons.favorite;
      case 'transaction': return Icons.payment;
      default: return Icons.notifications;
    }
  }

  Color _getColor() {
    switch (notification.type) {
      case 'message': return Colors.blue;
      case 'occupancy': return Colors.green;
      case 'favorite': return Colors.red;
      case 'transaction': return Colors.orange;
      default: return Colors.grey;
    }
  }

  String _formatTime() {
    if (notification.createdAt != null) {
      final now = DateTime.now();
      final difference = now.difference(notification.createdAt!);
      
      if (difference.inMinutes < 60) {
        return 'Il y a ${difference.inMinutes} min';
      } else if (difference.inHours < 24) {
        return 'Il y a ${difference.inHours} h';
      } else if (difference.inDays < 7) {
        return 'Il y a ${difference.inDays} j';
      } else {
        return DateFormat('dd/MM/yyyy', 'fr').format(notification.createdAt);
      }
    }
    return '';
  }
}
