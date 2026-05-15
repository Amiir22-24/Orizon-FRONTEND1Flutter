// lib/core/services/chat_service.dart
import 'api_service.dart';
import '../models/conversation.dart';
import '../models/chat_message.dart';

class ChatService {
  // ========== CONVERSATIONS ==========

  /// Create a new conversation for a property
  Future<Conversation> createConversation({
    required int propertyId,
    int? clientId,
  }) async {
    try {
      final response = await ApiService.post('/chat/conversations', data: {
        'property_id': propertyId.toString(),
        if (clientId != null) 'client_id': clientId.toString(),
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data['success']) {
          return Conversation.fromJson(data['data']);
        }
      }

      throw Exception('Erreur lors de la création de la conversation');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Get conversations for current user
  Future<List<Conversation>> getConversations({
    String? status,
    int page = 1,
  }) async {
    try {
final response = await ApiService.get('/chat/conversations', params: {
        if (status != null) 'status': status,
        'page': page,
        'per_page': 20,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          try {
            final dataMap = data['data'] as Map<String, dynamic>;
            if (dataMap['data'] is List) {
              final conversationsList = dataMap['data'] as List;
              return conversationsList
                  .where((json) => json != null && json is Map<String, dynamic>)
                  .map((json) => Conversation.fromJson(json as Map<String, dynamic>))
                  .toList();
            }
          } catch (e) {

          }
        }
      }

      return [];
    } catch (e) {

      return [];
    }
  }

  /// Get conversations for agent (all conversations assigned to agent)
  Future<List<Conversation>> getAgentConversations({int page = 1}) async {
    try {
      final response = await ApiService.get('/agent/conversations', params: {
        'page': page,
        'per_page': 20,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          try {
            final dataMap = data['data'] as Map<String, dynamic>;
            if (dataMap['data'] is List) {
              final conversationsList = dataMap['data'] as List;
              return conversationsList
                  .where((json) => json != null && json is Map<String, dynamic>)
                  .map((json) => Conversation.fromJson(json as Map<String, dynamic>))
                  .toList();
            }
          } catch (e) {

          }
        }
      }

      return [];
    } catch (e) {

      return [];
    }
  }

  /// Get all conversations for admin oversight
  Future<List<Conversation>> getAllConversationsForAdmin({int page = 1}) async {
    try {
      final response = await ApiService.get('/chat/conversations', params: { // Admin uses same with auth
        'page': page,
        'per_page': 30,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          try {
            final dataMap = data['data'] as Map<String, dynamic>;
            if (dataMap['data'] is List) {
              final conversationsList = dataMap['data'] as List;
              return conversationsList
                  .where((json) => json != null && json is Map<String, dynamic>)
                  .map((json) => Conversation.fromJson(json as Map<String, dynamic>))
                  .toList();
            }
          } catch (e) {

          }
        }
      }

      return [];
    } catch (e) {

      return [];
    }
  }

  /// Get single conversation
  Future<Conversation?> getConversation(int conversationId) async {
    try {
      final response = await ApiService.get('/chat/conversations/$conversationId');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return Conversation.fromJson(data['data']);
        }
      }

      return null;
    } catch (e) {

      return null;
    }
  }

  /// Close a conversation
  Future<bool> closeConversation(int conversationId) async {
    try {
      final response = await ApiService.post('/chat/conversations/$conversationId/close', data: {});

      if (response.statusCode == 200) {
        final data = response.data;
        return data['success'] ?? false;
      }

      return false;
    } catch (e) {

      return false;
    }
  }

  // ========== MESSAGES ==========

  /// Get messages for a conversation
  Future<List<ChatMessage>> getMessages({
    required int conversationId,
    int page = 1,
  }) async {
    try {
      final response = await ApiService.get('/chat/conversations/$conversationId/messages', params: {
        'page': page,
        'per_page': 50,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          try {
            final dataMap = data['data'] as Map<String, dynamic>;
            if (dataMap['data'] is List) {
              final messagesList = dataMap['data'] as List;
              return messagesList
                  .where((json) => json != null && json is Map<String, dynamic>)
                  .map((json) => ChatMessage.fromJson(json as Map<String, dynamic>))
                  .toList();
            }
          } catch (e) {

          }
        }
      }

      return [];
    } catch (e) {

      return [];
    }
  }

  /// Send a message
  Future<ChatMessage> sendMessage({
    required int conversationId,
    required String message,
    String type = 'text',
  }) async {
    try {
      final response = await ApiService.post(
        '/chat/conversations/$conversationId/messages',
        data: {
          'message': message,
          'type': type,
        },
      );

      if (response.statusCode == 201) {
        final data = response.data;
        if (data['success']) {
          return ChatMessage.fromJson(data['data']);
        }
      }

      throw Exception('Erreur lors de l\'envoi du message');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Send visit request message
  Future<ChatMessage> sendVisitRequest({
    required int conversationId,
    required String propertyTitle,
  }) async {
    return sendMessage(
      conversationId: conversationId,
      message: ChatMessageTemplates.visitRequest(propertyTitle),
      type: 'visit_request',
    );
  }

  /// Send property confirmation message
  Future<ChatMessage> sendPropertyConfirmation({
    required int conversationId,
    required String propertyTitle,
  }) async {
    return sendMessage(
      conversationId: conversationId,
      message: ChatMessageTemplates.propertyConfirmed(propertyTitle),
      type: 'property_confirmed',
    );
  }

  /// Mark message as read
  Future<bool> markMessageAsRead(int messageId) async {
    try {
      final response = await ApiService.post('/chat/messages/$messageId/read', data: {});

      if (response.statusCode == 200) {
        final data = response.data;
        return data['success'] ?? false;
      }

      return false;
    } catch (e) {

      return false;
    }
  }

  /// Mark all messages in conversation as read
  Future<bool> markConversationAsRead(int conversationId) async {
    try {
      final response = await ApiService.post('/chat/conversations/$conversationId/read', data: {});

      if (response.statusCode == 200) {
        final data = response.data;
        return data['success'] ?? false;
      }

      return false;
    } catch (e) {

      return false;
    }
  }

  // ========== CONVENIENCE METHODS ==========

  /// Start a conversation and send initial message
  Future<Conversation> startConversation({
    required int propertyId,
    int? clientId,
    String? initialMessage,
  }) async {
    try {
      // First create the conversation
      final conversation = await createConversation(
        propertyId: propertyId,
        clientId: clientId,
      );

      // Then send initial message if provided
      if (initialMessage != null && initialMessage.isNotEmpty) {
        await sendMessage(
          conversationId: conversation.id,
          message: initialMessage,
        );
      }

      return conversation;
    } catch (e) {
      throw Exception('Erreur lors du démarrage de la conversation: $e');
    }
  }

  /// Get or create conversation for property
  Future<Conversation> getOrCreateConversation({
    required int propertyId,
    int? agentId,
    int? clientId,
  }) async {
    try {
      final response = await ApiService.post('/chat/conversations/get-or-create', data: {
        'property_id': propertyId,
        if (agentId != null) 'agent_id': agentId,
        if (clientId != null) 'client_id': clientId,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data['success']) {
          return Conversation.fromJson(data['data']);
        }
      }

      throw Exception('Erreur lors de la récupération de la conversation');
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}

