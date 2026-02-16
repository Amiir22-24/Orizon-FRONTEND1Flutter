import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../core/models/notification.dart' as app_notif;
import '../../chat/screens/chat_detail_screen.dart';

class AgentNotificationsScreen extends StatefulWidget {
  const AgentNotificationsScreen({super.key});

  @override
  State<AgentNotificationsScreen> createState() => _AgentNotificationsScreenState();
}

class _AgentNotificationsScreenState extends State<AgentNotificationsScreen> {
  String? _selectedType;
  final List<String> _types = ['all', 'message', 'validation', 'occupancy', 'commission'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadNotifications());
  }

  Future<void> _loadNotifications() async {
    context.read<NotificationProvider>().fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final notificationProvider = context.watch<NotificationProvider>();

    // Calculate specific counts
    final totalCount = notificationProvider.notifications.length;
    final unreadCount = notificationProvider.unreadCount;
    final occupancyCount = notificationProvider.notifications
        .where((n) => n.type == 'occupancy_validated' || n.type == 'occupancy')
        .length;
    final messageCount = notificationProvider.notifications
        .where((n) => n.type == 'message' || n.type == 'client_message')
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Notifications'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          if (notificationProvider.notifications.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.done_all),
              onPressed: () => notificationProvider.markAllAsRead(),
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
                  final isSelected = _selectedType == type || (_selectedType == null && type == 'all');
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(_getTypeLabel(type)),
                      selected: isSelected,
                      onSelected: (selected) => setState(() => _selectedType = selected ? type : null),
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
          
          // Stats row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildStatChip(
                  icon: Icons.notifications,
                  label: 'Total',
                  value: totalCount.toString(),
                  color: Colors.blue,
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  icon: Icons.mark_email_unread,
                  label: 'Non lues',
                  value: unreadCount.toString(),
                  color: Colors.orange,
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  icon: Icons.chat,
                  label: 'Messages',
                  value: messageCount.toString(),
                  color: Colors.blue[700]!,
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  icon: Icons.home,
                  label: 'Occupations',
                  value: occupancyCount.toString(),
                  color: Colors.green,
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
          Text(
            '$value ',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color.withValues(alpha: 0.8 * 255),
            ),
          ),
        ],
      ),
    );
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'message':
        return 'Messages';
      case 'validation':
        return 'Validations';
      case 'occupancy':
        return 'Occupations';
      case 'commission':
        return 'Commissions';
      default:
        return 'Toutes';
    }
  }

  Widget _buildNotificationsList(NotificationProvider notificationProvider) {
    if (notificationProvider.isLoading && notificationProvider.notifications.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    List<app_notif.NotificationModel> filteredNotifications = notificationProvider.notifications;
    
    if (_selectedType != null && _selectedType != 'all') {
      if (_selectedType == 'message') {
        // Include both 'message' and 'client_message' types
        filteredNotifications = notificationProvider.notifications
            .where((n) => n.type == 'message' || n.type == 'client_message')
            .toList();
      } else if (_selectedType == 'occupancy') {
        // Include both 'occupancy' and 'occupancy_validated' types
        filteredNotifications = notificationProvider.notifications
            .where((n) => n.type == 'occupancy' || n.type == 'occupancy_validated')
            .toList();
      } else {
        filteredNotifications = notificationProvider.notifications
            .where((n) => n.type == _selectedType)
            .toList();
      }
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
    final groupedNotifications = <String, List<app_notif.NotificationModel>>{};
    for (final notification in filteredNotifications) {
      final dateKey = notification.createdAt != null
          ? DateFormat('yyyy-MM-dd').format(notification.createdAt!)
          : 'N/A';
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
              ...notifications.map((notification) => AgentNotificationTile(
                notification: notification,
                onTap: () => _handleTap(notification),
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

  void _handleTap(app_notif.NotificationModel notification) {
    if (!notification.isRead) {
      context.read<NotificationProvider>().markAsRead(notification.id);
    }
    
    // Handle navigation based on notification type
    if (notification.type == 'client_message' || notification.type == 'message') {
      // Navigate to chat if conversation_id is available
      if (notification.data['conversation_id'] != null) {
        // Could navigate to chat detail screen
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Aller à la conversation: ${notification.title}')),
        );
      }
    } else if (notification.type == 'occupancy_validated' || notification.type == 'occupancy') {
      // Navigate to property occupancy
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Occupation validée: ${notification.title}')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Notification: ${notification.title}')),
      );
    }
  }
}

class AgentNotificationTile extends StatelessWidget {
  final app_notif.NotificationModel notification;
  final VoidCallback onTap;

  const AgentNotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasUnread = !notification.isRead;
    final (iconData, color) = _getIconAndColor();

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
                          style: TextStyle(fontSize: 11, color: Colors.grey[400]),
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

  (IconData, Color) _getIconAndColor() {
    switch (notification.type) {
      case 'message':
      case 'client_message':
        return (Icons.chat, Colors.blue);
      case 'validation':
        return (Icons.verified, Colors.purple);
      case 'occupancy':
      case 'occupancy_validated':
        return (Icons.home, Colors.green);
      case 'commission':
        return (Icons.attach_money, Colors.amber);
      default:
        return (Icons.notifications, Colors.grey);
    }
  }

  String _formatTime() {
    if (notification.createdAt != null) {
      final difference = DateTime.now().difference(notification.createdAt!);
      if (difference.inMinutes < 60) {
        return 'Il y a ${difference.inMinutes} min';
      }
      if (difference.inHours < 24) {
        return 'Il y a ${difference.inHours} h';
      }
      if (difference.inDays < 7) {
        return 'Il y a ${difference.inDays} j';
      }
      return DateFormat('dd/MM/yyyy', 'fr').format(notification.createdAt!);
    }
    return '';
  }
}

