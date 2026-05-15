// lib/core/providers/chat_provider.dart
import 'package:flutter/material.dart';
import '../models/conversation.dart';
import '../models/chat_message.dart';
import '../services/chat_service.dart';

class ChatProvider with ChangeNotifier {
  final ChatService _chatService = ChatService();

  List<Conversation> _conversations = [];
  List<ChatMessage> _currentMessages = [];
  Conversation? _currentConversation;
  bool _isLoading = false;
  bool _isSending = false;
  String? _errorMessage;
  int _totalUnreadCount = 0;

  // Getters
  List<Conversation> get conversations => _conversations;
  List<ChatMessage> get currentMessages => _currentMessages;
  Conversation? get currentConversation => _currentConversation;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get errorMessage => _errorMessage;
  int get totalUnreadCount => _totalUnreadCount;

  // ========== CONVERSATIONS ==========

  Future<void> fetchConversations({String? status}) async {
    _isLoading = true;
    _errorMessage = null;

    try {
      _conversations = await _chatService.getConversations(status: status);
      _calculateTotalUnread();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAgentConversations() async {
    _isLoading = true;
    _errorMessage = null;

    try {
      _conversations = await _chatService.getAgentConversations();
      _calculateTotalUnread();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAdminConversations() async {
    _isLoading = true;
    _errorMessage = null;

    try {
      _conversations = await _chatService.getAllConversationsForAdmin();
      _calculateTotalUnread();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Conversation?> getConversation(int conversationId) async {
    try {
      return await _chatService.getConversation(conversationId);
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    }
  }

  Future<bool> closeConversation(int conversationId) async {
    try {
      final success = await _chatService.closeConversation(conversationId);
      if (success) {
        // Update local list
        final index = _conversations.indexWhere((c) => c.id == conversationId);
        if (index != -1) {
          _conversations[index] = _conversations[index].copyWith(status: 'closed');
          notifyListeners();
        }
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // ========== MESSAGES ==========

  Future<void> fetchMessages(int conversationId, {bool loadMore = false}) async {
    if (_isLoading && loadMore) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final page = loadMore ? (_currentMessages.length / 50).floor() + 1 : 1;
      final newMessages = await _chatService.getMessages(
        conversationId: conversationId,
        page: page,
      );

      if (loadMore) {
        _currentMessages = [...newMessages, ..._currentMessages];
      } else {
        _currentMessages = newMessages;
        // Mark conversation as read
        await _chatService.markConversationAsRead(conversationId);
      }

      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ChatMessage?> sendMessage({
    required int conversationId,
    required String message,
    String type = 'text',
  }) async {
    if (_isSending) return null;

    _isSending = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newMessage = await _chatService.sendMessage(
        conversationId: conversationId,
        message: message,
        type: type,
      );
      
      _currentMessages = [..._currentMessages, newMessage];
      
      // Update conversation last message
      final convIndex = _conversations.indexWhere((c) => c.id == conversationId);
      if (convIndex != -1) {
        _conversations[convIndex] = _conversations[convIndex].copyWith(
          lastMessage: message,
          lastMessageAt: newMessage.createdAt,
        );
      }
      
      notifyListeners();
      return newMessage;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  Future<bool> sendVisitRequest({
    required int conversationId,
    required String propertyTitle,
  }) async {
    final message = await _chatService.sendVisitRequest(
      conversationId: conversationId,
      propertyTitle: propertyTitle,
    );
    
    _currentMessages = [..._currentMessages, message];
    notifyListeners();
    return true;
  }

  Future<bool> sendPropertyConfirmation({
    required int conversationId,
    required String propertyTitle,
  }) async {
    final message = await _chatService.sendPropertyConfirmation(
      conversationId: conversationId,
      propertyTitle: propertyTitle,
    );
    
    _currentMessages = [..._currentMessages, message];
    notifyListeners();
    return true;
  }

  // ========== CONVENIENCE METHODS ==========

  Future<Conversation> startConversation({
    required int propertyId,
    int? clientId,
    String? initialMessage,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final conversation = await _chatService.startConversation(
        propertyId: propertyId,
        clientId: clientId,
        initialMessage: initialMessage,
      );
      
      _conversations.insert(0, conversation);
      notifyListeners();
      return conversation;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Conversation> getOrCreateConversation({
    required int propertyId,
    int? agentId,
    int? clientId,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final conversation = await _chatService.getOrCreateConversation(
        propertyId: propertyId,
        agentId: agentId,
        clientId: clientId,
      );
      
      // Add to list if not exists
      if (!_conversations.any((c) => c.id == conversation.id)) {
        _conversations.insert(0, conversation);
        notifyListeners();
      }
      
      return conversation;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ========== STATE MANAGEMENT ==========

  void setCurrentConversation(Conversation conversation) {
    _currentConversation = conversation;
    _currentMessages = [];
    notifyListeners();
  }

  void clearCurrentConversation() {
    _currentConversation = null;
    _currentMessages = [];
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _calculateTotalUnread() {
    _totalUnreadCount = _conversations.fold(0, (sum, conv) => sum + (conv.unreadCount ?? 0));
    notifyListeners();
  }

  // For real-time updates (called from WebSocket or polling)
  void addNewMessage(ChatMessage message) {
    // Add message to current conversation if it matches
    if (_currentConversation != null && 
        message.conversationId == _currentConversation!.id) {
      _currentMessages = [..._currentMessages, message];
      notifyListeners();
    }
    
    // Update conversation in list
    final convIndex = _conversations.indexWhere((c) => c.id == message.conversationId);
    if (convIndex != -1) {
      _conversations[convIndex] = _conversations[convIndex].copyWith(
        lastMessage: message.message,
        lastMessageAt: message.createdAt,
        unreadCount: (_conversations[convIndex].unreadCount ?? 0) + 1,
      );
      _calculateTotalUnread();
    }
  }

  void refreshUnreadCount() {
    _calculateTotalUnread();
  }
}

// Extension to create copy of Conversation with updated fields
extension ConversationCopy on Conversation {
  Conversation copyWith({
    int? id,
    int? propertyId,
    int? clientId,
    int? agentId,
    int? adminId,
    String? status,
    String? lastMessage,
    DateTime? lastMessageAt,
    DateTime? createdAt,
    DateTime? closedAt,
    String? clientName,
    String? agentName,
    int? unreadCount,
  }) {
    return Conversation(
      id: id ?? this.id,
      propertyId: propertyId ?? this.propertyId,
      clientId: clientId ?? this.clientId,
      agentId: agentId ?? this.agentId,
      adminId: adminId ?? this.adminId,
      property: property,
      status: status ?? this.status,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      createdAt: createdAt ?? this.createdAt,
      closedAt: closedAt ?? this.closedAt,
      clientName: clientName ?? this.clientName,
      agentName: agentName ?? this.agentName,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

