// lib/core/services/notification_polling_service.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'api_service.dart';
import '../providers/notification_provider.dart';
import '../providers/chat_provider.dart';

/// Service de polling pour les notifications et messages en temps réel
/// Utilise un Timer pour vérifier périodiquement les nouvelles notifications
/// Alternative légère aux WebSockets
class NotificationPollingService {
  static NotificationPollingService? _instance;
  static NotificationPollingService get instance {
    _instance ??= NotificationPollingService();
    return _instance!;
  }

  Timer? _notificationTimer;
  Timer? _chatTimer;
  Duration _notificationInterval = const Duration(seconds: 30); // 30 secondes
  Duration _chatInterval = const Duration(seconds: 15); // 15 secondes
  bool _isPolling = false;
  int _lastNotificationId = 0;
  int _lastMessageId = 0;

  // Callbacks pour les mises à jour
  Function()? onNotificationReceived;
  Function()? onMessageReceived;

  // ========== CONFIGURATION ==========

  /// Configure les intervalles de polling
  void setIntervals({
    Duration? notificationInterval,
    Duration? chatInterval,
  }) {
    if (notificationInterval != null) {
      _notificationInterval = notificationInterval;
    }
    if (chatInterval != null) {
      _chatInterval = chatInterval;
    }
  }

  /// Active/désactive le polling (ex: quand l'app est en arrière-plan)
  void setPollingEnabled(bool enabled) {
    if (enabled && !_isPolling) {
      startPolling();
    } else if (!enabled && _isPolling) {
      stopPolling();
    }
  }

  // ========== POLLING CONTRÔLE ==========

  /// Démarre le polling pour les notifications et messages
  void startPolling() {
    if (_isPolling) return;

    _isPolling = true;
    debugPrint('[NotificationPolling] Démarrage du polling...');

    // Démarrer le polling des notifications
    _startNotificationPolling();

    // Démarrer le polling des messages chat
    _startChatPolling();

    // Initial fetch
    _fetchInitialData();
  }

  /// Arrête le polling
  void stopPolling() {
    if (!_isPolling) return;

    _isPolling = false;
    _notificationTimer?.cancel();
    _chatTimer?.cancel();
    _notificationTimer = null;
    _chatTimer = null;
    debugPrint('[NotificationPolling] Polling arrêté');
  }

  /// Redémarre le polling (utile après une reconnexion réseau)
  void restartPolling() {
    stopPolling();
    startPolling();
  }

  // ========== NOTIFICATION POLLING ==========

  void _startNotificationPolling() {
    _notificationTimer?.cancel();
    _notificationTimer = Timer.periodic(
      _notificationInterval,
      (_) => _pollNotifications(),
    );
  }

  Future<void> _pollNotifications() async {
    try {
      final response = await ApiService.get('/notifications/latest', params: {
        'since_id': _lastNotificationId,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> newNotifications = data['data'] as List<dynamic>;
          
          if (newNotifications.isNotEmpty) {
            // Mettre à jour le dernier ID
            _lastNotificationId = newNotifications.first['id'] ?? 0;
            
            // Déclencher le callback
            onNotificationReceived?.call();
            
            debugPrint('[NotificationPolling] ${newNotifications.length} nouvelle(s) notification(s)');
          }
        }
      }
    } catch (e) {
      debugPrint('[NotificationPolling] Erreur polling notifications: $e');
    }
  }

  // ========== CHAT POLLING ==========

  void _startChatPolling() {
    _chatTimer?.cancel();
    _chatTimer = Timer.periodic(
      _chatInterval,
      (_) => _pollChatMessages(),
    );
  }

  Future<void> _pollChatMessages() async {
    try {
      // Récupérer les conversations actives
      final response = await ApiService.get('/conversations/unread-messages');
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> newMessages = data['data'] as List<dynamic>;
          
          if (newMessages.isNotEmpty) {
            // Mettre à jour le dernier ID
            _lastMessageId = newMessages.first['id'] ?? 0;
            
            // Déclencher le callback
            onMessageReceived?.call();
            
            debugPrint('[NotificationPolling] ${newMessages.length} nouveau(x) message(s)');
          }
        }
      }
    } catch (e) {
      debugPrint('[NotificationPolling] Erreur polling chat: $e');
    }
  }

  // ========== INITIAL DATA FETCH ==========

  Future<void> _fetchInitialData() async {
    try {
      // Charger les notifications initiales
      await ApiService.get('/notifications');
      
      // Charger les messages non lus
      await ApiService.get('/conversations/unread-count');
      
      debugPrint('[NotificationPolling] Données initiales chargées');
    } catch (e) {
      debugPrint('[NotificationPolling] Erreur fetch initial: $e');
    }
  }

  // ========== SYNC MANUAL ==========

  /// Force un refresh manuel des notifications
  Future<void> refreshNotifications(BuildContext context) async {
    final notificationProvider = context.read<NotificationProvider>();
    await notificationProvider.fetchNotifications();
  }

  /// Force un refresh manuel des conversations
  Future<void> refreshConversations(BuildContext context) async {
    final chatProvider = context.read<ChatProvider>();
    await chatProvider.fetchConversations();
  }

  /// Rafraîchit tout (notifications + chat)
  Future<void> refreshAll(BuildContext context) async {
    await Future.wait([
      refreshNotifications(context),
      refreshConversations(context),
    ]);
  }

  // ========== NETWORK LISTENER ==========

  /// Callback à appeler quand la connexion réseau est rétablie
  void onNetworkReconnected() {
    debugPrint('[NotificationPolling] Connexion réseau rétablie');
    restartPolling();
  }

  /// Callback à appeler quand la connexion réseau est perdue
  void onNetworkDisconnected() {
    debugPrint('[NotificationPolling] Connexion réseau perdue');
    // Le polling continuera mais les requêtes échoueront
    // Pas besoin d'arrêter complètement
  }

  // ========== ETAT ==========

  bool get isPolling => _isPolling;
  Duration get notificationInterval => _notificationInterval;
  Duration get chatInterval => _chatInterval;
}

// ========== UTILITAIRE POUR INTÉGRATION ==========

/// Widget pour automatiquement démarrer le polling dans l'app
class NotificationPollingScope extends StatefulWidget {
  final Widget child;
  final bool autoStart;

  const NotificationPollingScope({
    super.key,
    required this.child,
    this.autoStart = true,
  });

  @override
  State<NotificationPollingScope> createState() => _NotificationPollingScopeState();
}

class _NotificationPollingScopeState extends State<NotificationPollingScope> {
  @override
  void initState() {
    super.initState();
    if (widget.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        NotificationPollingService.instance.startPolling();
      });
    }
  }

  @override
  void dispose() {
    NotificationPollingService.instance.stopPolling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mettre à jour les compteurs de badges quand nouvelles notifications
    NotificationPollingService.instance.onNotificationReceived = () {
      if (mounted) {
        // Force refresh des providers
        context.read<NotificationProvider>().fetchNotifications();
      }
    };

    NotificationPollingService.instance.onMessageReceived = () {
      if (mounted) {
        // Force refresh du chat
        context.read<ChatProvider>().fetchConversations();
      }
    };

    return widget.child;
  }
}

