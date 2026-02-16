// lib/features/notifications/screens/notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../core/models/notification.dart';
import '../widgets/notification_tile.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  void _loadNotifications() {
    final provider = context.read<NotificationProvider>();
    provider.fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, provider, child) {
              if (provider.unreadCount > 0) {
                return TextButton(
                  onPressed: () => provider.markAllAsRead(),
                  child: const Text('Tout marquer lu'),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, child) {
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

          if (provider.notifications.isEmpty) {
            return const Center(
              child: Text('Aucune notification'),
            );
          }

          return ListView.builder(
            itemCount: provider.notifications.length,
            itemBuilder: (context, index) {
              final notification = provider.notifications[index];
              return NotificationTile(
                notification: notification,
                onTap: () => _handleNotificationTap(notification),
                onMarkAsRead: () => provider.markAsRead(notification.id),
                onDelete: () => provider.deleteNotification(notification.id),
              );
            },
          );
        },
      ),
    );
  }

  void _handleNotificationTap(NotificationModel notification) {
    // Marquer comme lu si pas déjà
    if (!notification.isRead) {
      context.read<NotificationProvider>().markAsRead(notification.id);
    }

    // Naviguer selon le type
    switch (notification.type) {
      case 'PropertyValidated':
      case 'PropertyRejected':
      case 'NewInquiry':
      case 'NewViewing':
        // Naviguer vers détail propriété
        final propertyId = notification.data['property_id'];
        if (propertyId != null) {
          // TODO: Navigate to property details
        }
        break;
      case 'AgentValidated':
      case 'OwnerValidated':
        // Naviguer vers profil
        // TODO: Navigate to profile
        break;
      case 'PaymentReceived':
      case 'AgentCommission':
      case 'WithdrawalProcessed':
        // Naviguer vers paiements
        // TODO: Navigate to payments
        break;
      case 'SubscriptionExpiring':
        // Naviguer vers abonnements
        // TODO: Navigate to subscriptions
        break;
      default:
        break;
    }
  }
}
