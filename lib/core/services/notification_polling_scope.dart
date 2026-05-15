import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/notification_provider.dart';
import '../providers/chat_provider.dart';
import 'notification_polling_service.dart';

class NotificationPollingScope extends StatefulWidget {
  final Widget child;

  const NotificationPollingScope({
    super.key,
    required this.child,
  });

  @override
  State<NotificationPollingScope> createState() =>
      _NotificationPollingScopeState();
}

class _NotificationPollingScopeState extends State<NotificationPollingScope> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final service = NotificationPollingService();

      // 🔔 Callback notifications
      service.onNotificationReceived = () {
        if (mounted) {
          context.read<NotificationProvider>().fetchNotifications();
        }
      };

      // 💬 Callback messages
      service.onMessageReceived = () {
        if (mounted) {
          context.read<ChatProvider>().fetchConversations();
        }
      };

      // ❌ IMPORTANT : NE PAS démarrer ici
    });
  }

  @override
  void dispose() {
    NotificationPollingService().stopPolling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}