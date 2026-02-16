// lib/features/notifications/widgets/notification_tile.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/models/notification.dart';

class NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  final VoidCallback onMarkAsRead;
  final VoidCallback onDelete;

  const NotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
    required this.onMarkAsRead,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('notification_${notification.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) => onDelete(),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getIconColor(),
          child: Icon(_getIcon(), color: Colors.white),
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.message),
            const SizedBox(height: 4),
            Text(
              DateFormat('dd/MM/yyyy HH:mm').format(notification.createdAt),
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: notification.isRead
            ? null
            : Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
        onTap: onTap,
        onLongPress: notification.isRead ? null : onMarkAsRead,
      ),
    );
  }

  IconData _getIcon() {
    switch (notification.type) {
      case 'PropertyValidated':
        return Icons.check_circle;
      case 'AgentValidated':
      case 'OwnerValidated':
        return Icons.verified_user;
      case 'PropertyRejected':
        return Icons.cancel;
      case 'NewInquiry':
        return Icons.message;
      case 'NewViewing':
        return Icons.visibility;
      case 'PaymentReceived':
        return Icons.payment;
      case 'AgentCommission':
        return Icons.attach_money;
      case 'SubscriptionExpiring':
        return Icons.warning;
      case 'WithdrawalProcessed':
        return Icons.account_balance_wallet;
      default:
        return Icons.notifications;
    }
  }

  Color _getIconColor() {
    switch (notification.type) {
      case 'PropertyValidated':
      case 'AgentValidated':
      case 'OwnerValidated':
        return Colors.green;
      case 'PropertyRejected':
        return Colors.red;
      case 'PaymentReceived':
      case 'AgentCommission':
        return Colors.blue;
      case 'SubscriptionExpiring':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
