import 'dart:async';
import 'package:flutter/material.dart';
import 'api_service.dart';

import '../providers/notification_provider.dart';
import '../providers/chat_provider.dart';

class NotificationPollingService {
  static final NotificationPollingService _instance =
  NotificationPollingService._internal();

  factory NotificationPollingService() => _instance;

  NotificationPollingService._internal();

  Timer? _notificationTimer;
  Timer? _chatTimer;

  bool _isPolling = false;

  Duration notificationInterval = const Duration(seconds: 30);
  Duration chatInterval = const Duration(seconds: 15);

  int _lastNotificationId = 0;
  int _lastMessageId = 0;

  bool _fetchingNotifications = false;
  bool _fetchingMessages = false;

  Function()? onNotificationReceived;
  Function()? onMessageReceived;

  // ================= START =================

  void startPolling() {
    if (_isPolling) return;

    _isPolling = true;

    debugPrint('[Polling] START');

    _startNotifications();
    _startChat();
    _initialFetch();
  }

  void stopPolling() {
    if (!_isPolling) return;

    _isPolling = false;

    _notificationTimer?.cancel();
    _chatTimer?.cancel();

    debugPrint('[Polling] STOP');
  }

  // ================= NOTIFICATIONS =================

  void _startNotifications() {
    _notificationTimer?.cancel();

    _notificationTimer = Timer.periodic(
      notificationInterval,
          (_) => _fetchNotifications(),
    );
  }

  Future<void> _fetchNotifications() async {
    if (_fetchingNotifications) return;
    _fetchingNotifications = true;

    try {
      final res = await ApiService.get(
        '/notifications',
        params: {'since_id': _lastNotificationId},
      );

      if (res.statusCode == 200) {
        final data = res.data;
        final list = _extractList(data['data']);

        if (list.isNotEmpty) {
          _lastNotificationId = list.first['id'] ?? _lastNotificationId;
          onNotificationReceived?.call();

          debugPrint('[Polling] notifications: ${list.length}');
        }
      }
    } catch (e) {
      debugPrint('[Polling ERROR notifications] $e');
    } finally {
      _fetchingNotifications = false;
    }
  }

  // ================= CHAT =================

  void _startChat() {
    _chatTimer?.cancel();

    _chatTimer = Timer.periodic(
      chatInterval,
          (_) => _fetchMessages(),
    );
  }

  Future<void> _fetchMessages() async {
    if (_fetchingMessages) return;
    _fetchingMessages = true;

    try {
      final res = await ApiService.get(
        '/chat/conversations',
        params: {'unread': true},
      );

      if (res.statusCode == 200) {
        final data = res.data;
        final list = _extractList(data['data']);

        if (list.isNotEmpty) {
          _lastMessageId = list.first['id'] ?? _lastMessageId;
          onMessageReceived?.call();

          debugPrint('[Polling] messages: ${list.length}');
        }
      }
    } catch (e) {
      debugPrint('[Polling ERROR chat] $e');
    } finally {
      _fetchingMessages = false;
    }
  }

  // ================= INIT =================

  Future<void> _initialFetch() async {
    try {
      await ApiService.get('/notifications');
      await ApiService.get('/chat/conversations');
    } catch (_) {}
  }

  // ================= HELPERS =================

  List _extractList(dynamic data) {
    if (data == null) return [];
    if (data is List) return data;
    if (data is Map && data['data'] is List) return data['data'];
    return [];
  }

  bool get isPolling => _isPolling;
}