// lib/features/owner/screens/owner_notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../core/models/notification.dart' as app_notif;
import '../../property/screens/occupancy_screen.dart';

class OwnerNotificationsScreen extends StatefulWidget {
  const OwnerNotificationsScreen({super.key});

  @override
  State<OwnerNotificationsScreen> createState() => _OwnerNotificationsScreenState();
}

class _OwnerNotificationsScreenState extends State<OwnerNotificationsScreen>
    with SingleTickerProviderStateMixin {
  String? _selectedType;
  final List<String> _types = ['all', 'message', 'occupancy', 'payment', 'validation'];
  
  late TabController _tabController;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTabIndex = _tabController.index;
        // Map tab index to notification type
        switch (_currentTabIndex) {
          case 0: // Tous
            _selectedType = null;
            break;
          case 1: // Chatbot (messages)
            _selectedType = 'message';
            break;
          case 2: // Occupations
            _selectedType = 'occupancy';
            break;
        }
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadNotifications());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadNotifications() async {
    context.read<NotificationProvider>().fetchNotifications();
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
            IconButton(icon: const Icon(Icons.done_all), onPressed: () => notificationProvider.markAllAsRead(), tooltip: 'Tout marquer comme lu'),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadNotifications),
        ],
      ),
      body: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: _types.map((type) {
              final isSelected = _selectedType == type || (_selectedType == null && type == 'all');
              return Padding(padding: const EdgeInsets.only(right: 8), child: FilterChip(
                label: Text(_getTypeLabel(type)),
                selected: isSelected,
                onSelected: (selected) => setState(() => _selectedType = selected ? type : null),
                selectedColor: Theme.of(context).primaryColor,
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
              ));
            }).toList()),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(children: [
            _buildStatChip(icon: Icons.notifications, label: 'Total', value: notificationProvider.notifications.length.toString(), color: Colors.blue),
            const SizedBox(width: 12),
            _buildStatChip(icon: Icons.mark_email_unread, label: 'Non lues', value: notificationProvider.unreadCount.toString(), color: Colors.orange),
          ]),
        ),
        Expanded(child: _buildNotificationsList(notificationProvider)),
      ]),
    );
  }

  Widget _buildStatChip({required IconData icon, required String label, required String value, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1 * 255), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withValues(alpha: 0.3 * 255))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text('$value ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(fontSize: 11, color: color.withValues(alpha: 0.8 * 255))),
      ]),
    );
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'message': return 'Messages';
      case 'occupancy': return 'Occupations';
      case 'payment': return 'Paiements';
      case 'validation': return 'Validations';
      default: return 'Toutes';
    }
  }

  Widget _buildNotificationsList(NotificationProvider notificationProvider) {
    if (notificationProvider.isLoading && notificationProvider.notifications.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    List<app_notif.NotificationModel> filteredNotifications = notificationProvider.notifications;
    if (_selectedType != null && _selectedType != 'all') {
      filteredNotifications = notificationProvider.notifications.where((n) => n.type == _selectedType).toList();
    }

    if (filteredNotifications.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.notifications_off, size: 64, color: Colors.grey),
        const SizedBox(height: 16),
        const Text('Aucune notification', style: TextStyle(fontSize: 18, color: Colors.grey)),
      ]));
    }

    final groupedNotifications = <String, List<app_notif.NotificationModel>>{};
    for (final notification in filteredNotifications) {
      final dateKey = notification.createdAt != null ? DateFormat('yyyy-MM-dd').format(notification.createdAt!) : 'N/A';
      if (!groupedNotifications.containsKey(dateKey)) groupedNotifications[dateKey] = [];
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
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(_formatDate(date), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey))),
            ...notifications.map((notification) => OwnerNotificationTile(notification: notification, onTap: () => _handleTap(notification))),
            const SizedBox(height: 16),
          ]);
        },
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      if (DateFormat('yyyy-MM-dd').format(date) == DateFormat('yyyy-MM-dd').format(now)) return 'Aujourd\'hui';
      final yesterday = now.subtract(const Duration(days: 1));
      if (DateFormat('yyyy-MM-dd').format(date) == DateFormat('yyyy-MM-dd').format(yesterday)) return 'Hier';
      return DateFormat('EEEE d MMMM yyyy', 'fr').format(date);
    } catch (e) { return dateStr; }
  }

  void _handleTap(app_notif.NotificationModel notification) {
    if (!notification.isRead) context.read<NotificationProvider>().markAsRead(notification.id);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Notification: ${notification.title}')));
  }
}

class OwnerNotificationTile extends StatelessWidget {
  final app_notif.NotificationModel notification;
  final VoidCallback onTap;

  const OwnerNotificationTile({super.key, required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasUnread = !notification.isRead;
    final (iconData, color) = _getIconAndColor();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(12), child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: hasUnread ? LinearGradient(colors: [color.withValues(alpha: 0.05 * 255), Colors.white], begin: Alignment.topLeft, end: Alignment.bottomRight) : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: color.withValues(alpha: 0.1 * 255), borderRadius: BorderRadius.circular(12)), child: Icon(iconData, color: color, size: 24)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(notification.title, style: TextStyle(fontSize: 15, fontWeight: hasUnread ? FontWeight.bold : FontWeight.w500))),
              if (hasUnread) Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle)),
            ]),
            const SizedBox(height: 4),
            Text(notification.message, style: TextStyle(fontSize: 13, color: Colors.grey[600]), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            Row(children: [
              Icon(Icons.access_time, size: 12, color: Colors.grey[400]),
              const SizedBox(width: 4),
              Text(_formatTime(), style: TextStyle(fontSize: 11, color: Colors.grey[400])),
            ]),
          ])),
        ]),
      )),
    );
  }

  (IconData, Color) _getIconAndColor() {
    switch (notification.type) {
      case 'message': return (Icons.chat, Colors.blue);
      case 'occupancy': return (Icons.home, Colors.green);
      case 'payment': return (Icons.payment, Colors.orange);
      case 'validation': return (Icons.verified, Colors.purple);
      default: return (Icons.notifications, Colors.grey);
    }
  }

  String _formatTime() {
    if (notification.createdAt != null) {
      final difference = DateTime.now().difference(notification.createdAt!);
      if (difference.inMinutes < 60) return 'Il y a ${difference.inMinutes} min';
      if (difference.inHours < 24) return 'Il y a ${difference.inHours} h';
      if (difference.inDays < 7) return 'Il y a ${difference.inDays} j';
      return DateFormat('dd/MM/yyyy', 'fr').format(notification.createdAt!);
    }
    return '';
  }
}
