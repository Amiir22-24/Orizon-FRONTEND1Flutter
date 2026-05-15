// lib/core/models/conversation.dart
import 'property.dart';

class Conversation {
  final int id;
  final int propertyId;
  final int? clientId;
  final int? agentId;
  final int? adminId; // For oversight (can view but not participate)
  final Property? property;
  final String status; // 'active', 'closed'
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final DateTime createdAt;
  final DateTime? closedAt;
  
  // Temp fields for frontend
  final String? clientName;
  final String? agentName;
  final int? unreadCount;

  Conversation({
    required this.id,
    required this.propertyId,
    this.clientId,
    this.agentId,
    this.adminId,
    this.property,
    this.status = 'active',
    this.lastMessage,
    this.lastMessageAt,
    required this.createdAt,
    this.closedAt,
    this.clientName,
    this.agentName,
    this.unreadCount,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      propertyId: int.tryParse(json['property_id']?.toString() ?? '0') ?? 0,
      clientId: json['client_id'] != null ? int.tryParse(json['client_id'].toString()) : null,
      agentId: json['agent_id'] != null ? int.tryParse(json['agent_id'].toString()) : null,
      adminId: json['admin_id'] != null ? int.tryParse(json['admin_id'].toString()) : null,
      property: json['property'] != null ? Property.fromJson(json['property']) : null,
      status: json['status'] ?? 'active',
      lastMessage: json['last_message'],
      lastMessageAt: json['last_message_at'] != null 
          ? DateTime.parse(json['last_message_at']) 
          : null,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      closedAt: json['closed_at'] != null ? DateTime.parse(json['closed_at']) : null,
      clientName: json['client_name'],
      agentName: json['agent_name'],
      unreadCount: json['unread_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'property_id': propertyId,
      'client_id': clientId,
      'agent_id': agentId,
      'admin_id': adminId,
      'status': status,
      'last_message': lastMessage,
      'last_message_at': lastMessageAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'closed_at': closedAt?.toIso8601String(),
    };
  }

  bool get isActive => status == 'active';
  bool get isClosed => status == 'closed';
  bool get hasUnread => (unreadCount ?? 0) > 0;

  String get formattedDate {
    if (lastMessageAt != null) {
      final now = DateTime.now();
      final difference = now.difference(lastMessageAt!);
      
      if (difference.inMinutes < 1) {
        return 'À l\'instant';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes} min';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}j';
      } else {
        return '${lastMessageAt!.day}/${lastMessageAt!.month}/${lastMessageAt!.year}';
      }
    }
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }
}

