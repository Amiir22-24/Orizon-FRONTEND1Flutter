// lib/core/models/chat_message.dart

class ChatMessage {
  final int id;
  final int conversationId;
  final int senderId;
  final String senderType; // 'client', 'agent', 'admin'
  final String message;
  final String type; // 'text', 'visit_request', 'property_confirmed', 'system'
  final DateTime createdAt;
  final bool isRead;
  
  // Temp fields for frontend
  final String? senderName;
  final bool isFromCurrentUser;

  ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderType,
    required this.message,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.senderName,
    this.isFromCurrentUser = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      conversationId: int.tryParse(json['conversation_id']?.toString() ?? '0') ?? 0,
      senderId: int.tryParse(json['sender_id']?.toString() ?? '0') ?? 0,
      senderType: json['sender_type'] ?? 'client',
      message: json['message'] ?? '',
      type: json['type'] ?? 'text',
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      isRead: json['is_read'] ?? false,
      senderName: json['sender_name'],
      isFromCurrentUser: json['is_from_current_user'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'sender_id': senderId,
      'sender_type': senderType,
      'message': message,
      'type': type,
      'created_at': createdAt.toIso8601String(),
      'is_read': isRead,
    };
  }

  // Message type helpers
  bool get isText => type == 'text';
  bool get isVisitRequest => type == 'visit_request';
  bool get isPropertyConfirmed => type == 'property_confirmed';
  bool get isSystem => type == 'system';
  
  // Sender type helpers
  bool get isFromClient => senderType == 'client';
  bool get isFromAgent => senderType == 'agent';
  bool get isFromAdmin => senderType == 'admin';

  // Display helpers
  String get senderDisplayName {
    if (senderName != null && senderName!.isNotEmpty) {
      return senderName!;
    }
    switch (senderType) {
      case 'client':
        return 'Client';
      case 'agent':
        return 'Agent';
      case 'admin':
        return 'Admin';
      default:
        return 'Inconnu';
    }
  }

  String get typeDisplayText {
    switch (type) {
      case 'visit_request':
        return 'Demande de visite';
      case 'property_confirmed':
        return 'Propriété réservée';
      case 'system':
        return 'Système';
      default:
        return 'Message';
    }
  }
}

// Predefined message templates
class ChatMessageTemplates {
  static String visitRequest(String propertyTitle) {
    return 'Bonjour, je souhaiterais visiter cette propriété: $propertyTitle';
  }

  static String propertyConfirmed(String propertyTitle) {
    return 'Je confirme vouloir réserver cette propriété: $propertyTitle';
  }

  static String agentGreeting(String agentName) {
    return 'Bonjour $agentName, je suis intéressé par l\'une de vos propriétés.';
  }

  static String visitConfirmed(DateTime date, String time) {
    return 'Votre visite est confirmée pour le $date à $time';
  }

  static String propertyTaken(String propertyTitle) {
    return 'La propriété "$propertyTitle" a été réservée par un autre client.';
  }
}

