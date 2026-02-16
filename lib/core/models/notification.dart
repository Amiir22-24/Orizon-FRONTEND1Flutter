// lib/core/models/notification.dart
class NotificationModel {
  final int id;
  final String type;
  final String title;
  final String message;
  final Map<String, dynamic> data;
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.data,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      type: json['type'],
      title: json['title'],
      message: json['message'],
      data: json['data'] ?? {},
      isRead: json['is_read'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'message': message,
      'data': data,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Retourne la route de navigation selon le type de notification
  /// Permet de naviguer vers l'écran approprié quand l'utilisateur clique sur la notification
  String? get actionRoute {
    switch (type) {
      case 'PropertyValidated':
        if (data['property_id'] != null) {
          return '/properties/${data['property_id']}';
        }
        return null;
      case 'PropertyRejected':
        if (data['property_id'] != null) {
          return '/properties/${data['property_id']}';
        }
        return null;
      case 'PropertyAssignedToOwner':
        // Navigate to property details with agent and owner info
        if (data['property_id'] != null) {
          return '/admin/properties/${data['property_id']}';
        }
        return '/admin/properties';
      case 'AgentValidated':
        return '/profile';
      case 'OwnerValidated':
        return '/profile';
      case 'AgentRejected':
        return '/profile';
      case 'OwnerRejected':
        return '/profile';
      case 'NewAgentRegistration':
        // Navigate to admin validations with agents tab
        return '/admin/validations?tab=agents';
      case 'NewOwnerRegistration':
        // Navigate to admin validations with owners tab
        return '/admin/validations?tab=owners';
      case 'OccupancyValidated':
        if (data['occupancy_id'] != null) {
          return '/admin/occupancy/${data['occupancy_id']}';
        }
        return '/admin/occupancy';
      case 'TransactionCompleted':
        // Navigate to transaction details
        if (data['transaction_id'] != null) {
          return '/admin/transactions/${data['transaction_id']}';
        }
        return '/admin/transactions';
      case 'ContractUploaded':
        // Navigate to contracts screen with specific contract
        if (data['contract_id'] != null) {
          return '/admin/contracts/${data['contract_id']}';
        }
        return '/admin/contracts';
      case 'NewInquiry':
        if (data['inquiry_id'] != null) {
          return '/inquiries/${data['inquiry_id']}';
        }
        return '/chat';
      case 'NewViewing':
        if (data['viewing_id'] != null) {
          return '/viewings/${data['viewing_id']}';
        }
        return null;
      case 'PaymentReceived':
        return '/payments';
      case 'AgentCommission':
        return '/agent/commissions';
      case 'SubscriptionExpiring':
        return '/subscription';
      case 'WithdrawalProcessed':
        return '/owner/withdrawals';
      case 'NewMessage':
        if (data['conversation_id'] != null) {
          return '/chat/${data['conversation_id']}';
        }
        return '/chat';
      case 'PropertyInquiry':
        return '/properties/${data['property_id'] ?? 0}';
      case 'OccupancyReminder':
        return '/owner/occupancy';
      default:
        return '/notifications';
    }
  }

  /// Retourne l'icône selon le type de notification
  String get icon {
    switch (type) {
      case 'PropertyValidated':
      case 'PropertyRejected':
        return 'home';
      case 'AgentValidated':
      case 'AgentRejected':
      case 'OwnerValidated':
      case 'OwnerRejected':
        return 'person';
      case 'NewInquiry':
      case 'PropertyInquiry':
        return 'question_answer';
      case 'NewViewing':
        return 'event';
      case 'PaymentReceived':
      case 'AgentCommission':
        return 'attach_money';
      case 'SubscriptionExpiring':
        return 'card_membership';
      case 'WithdrawalProcessed':
        return 'account_balance_wallet';
      case 'NewMessage':
        return 'chat';
      case 'NewOwnerRegistration':
      case 'NewAgentRegistration':
        return 'how_to_reg';
      case 'OccupancyReminder':
        return 'event_note';
      // New notification types for Admin
      case 'PropertyAssignedToOwner':
        return 'home_work';
      case 'OccupancyValidated':
        return 'verified';
      case 'TransactionCompleted':
        return 'receipt_long';
      case 'ContractUploaded':
        return 'upload_file';
      default:
        return 'notifications';
    }
  }

  /// Get notification type category for filtering
  String get category {
    switch (type) {
      case 'PropertyValidated':
      case 'PropertyRejected':
      case 'PropertyAssignedToOwner':
        return 'property';
      case 'AgentValidated':
      case 'AgentRejected':
      case 'NewAgentRegistration':
        return 'agent';
      case 'OwnerValidated':
      case 'OwnerRejected':
      case 'NewOwnerRegistration':
        return 'owner';
      case 'OccupancyValidated':
      case 'OccupancyReminder':
        return 'occupancy';
      case 'PaymentReceived':
      case 'AgentCommission':
      case 'TransactionCompleted':
        return 'transaction';
      case 'WithdrawalProcessed':
        return 'withdrawal';
      case 'ContractUploaded':
        return 'contract';
      case 'NewInquiry':
      case 'PropertyInquiry':
      case 'NewViewing':
        return 'inquiry';
      case 'NewMessage':
        return 'message';
      case 'SubscriptionExpiring':
        return 'subscription';
      default:
        return 'other';
    }
  }

  /// Get display title for notification type
  String get typeDisplayTitle {
    switch (type) {
      case 'PropertyAssignedToOwner':
        return 'Propriété assignée';
      case 'OccupancyValidated':
        return 'Occupation validée';
      case 'TransactionCompleted':
        return 'Transaction effectuée';
      case 'NewAgentRegistration':
        return 'Nouvel agent';
      case 'NewOwnerRegistration':
        return 'Nouveau propriétaire';
      case 'ContractUploaded':
        return 'Contrat uploadé';
      default:
        return title;
    }
  }
}
