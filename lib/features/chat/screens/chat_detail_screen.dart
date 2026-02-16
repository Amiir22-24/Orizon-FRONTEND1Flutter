// lib/features/chat/screens/chat_detail_screen.dart
//
// Chat detail screen - WhatsApp style
// Features:
// - WhatsApp-style message bubbles (green for user, gray for others)
// - Property header with image
// - Agent/client name display
// - Read receipts (double checkmarks)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/models/conversation.dart';
import '../../../core/models/chat_message.dart';
import '../../../core/providers/chat_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/services/chat_service.dart';

class ChatDetailScreen extends StatefulWidget {
  final Conversation conversation;

  const ChatDetailScreen({super.key, required this.conversation});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ChatService _chatService = ChatService();
  bool _isAdmin = false;
  bool _isAgent = false;

  @override
  void initState() {
    super.initState();
    final authProvider = context.read<AuthProvider>();
    _isAdmin = authProvider.user?.isAdmin == true;
    _isAgent = authProvider.user?.isAgent == true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().setCurrentConversation(widget.conversation);
      context.read<ChatProvider>().fetchMessages(widget.conversation.id);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    context.read<ChatProvider>().clearCurrentConversation();
    super.dispose();
  }

  String _getInitials(String? name) {
    if (name == null || name.isEmpty) return '?';
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFE5DDD5), // WhatsApp background color
      appBar: _buildAppBar(chatProvider),
      body: Column(
        children: [
          // Property info header - WhatsApp style
          _buildPropertyHeader(),
          
          const Divider(height: 1, color: Colors.white24),
          
          // Messages - WhatsApp style
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/chat_background.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: _buildMessagesList(chatProvider),
            ),
          ),
          
          // Admin warning
          if (_isAdmin) _buildAdminWarning(),
          
          // Input area - WhatsApp style
          _buildInputArea(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(ChatProvider chatProvider) {
    final isAdmin = _isAdmin;
    final isAgent = _isAgent;
    
    // Determine who we're talking to
    final String title = isAdmin 
        ? '${widget.conversation.clientName ?? 'Client'} ↔ ${widget.conversation.agentName ?? 'Agent'}'
        : isAgent 
            ? widget.conversation.clientName ?? 'Client'
            : widget.conversation.agentName ?? 'Agent';
    
    final String avatarInitials = isAgent 
        ? _getInitials(widget.conversation.clientName)
        : _getInitials(widget.conversation.agentName);

    return AppBar(
      backgroundColor: const Color(0xFF075E54), // WhatsApp green
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      title: Row(
        children: [
          // Avatar
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3 * 255),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(
                avatarInitials,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                widget.conversation.property?.title ?? '',
                style: const TextStyle(
                  fontSize: 12, 
                  fontWeight: FontWeight.normal,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
      actions: [
        // Voice call
        IconButton(
          icon: const Icon(Icons.phone),
          onPressed: () {},
        ),
        // Video call
        IconButton(
          icon: const Icon(Icons.videocam),
          onPressed: () {},
        ),
        // More options
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            if (value == 'close' && !isAdmin && widget.conversation.isActive) {
              _confirmCloseConversation();
            } else if (value == 'view_property') {
              // Navigate to property
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'view_property',
              child: Row(
                children: [
                  Icon(Icons.home, size: 20),
                  SizedBox(width: 8),
                  Text('Voir la propriété'),
                ],
              ),
            ),
            if (!isAdmin && widget.conversation.isActive)
              const PopupMenuItem(
                value: 'close',
                child: Row(
                  children: [
                    Icon(Icons.close, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Fermer', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildPropertyHeader() {
    final property = widget.conversation.property;
    
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.grey[100],
      child: Row(
        children: [
          // Property image
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: property?.mainPhotoUrl ?? '',
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 60,
                height: 60,
                color: Colors.grey[300],
                child: const Icon(Icons.image),
              ),
              errorWidget: (context, url, error) => Container(
                width: 60,
                height: 60,
                color: Colors.grey[300],
                child: const Icon(Icons.image),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  property?.title ?? 'Propriété',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (property != null)
                  Text(
                    '${property.city}, ${property.region}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                if (property != null)
                  Text(
                    property.formattedPrice,
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList(ChatProvider chatProvider) {
    if (chatProvider.isLoading && chatProvider.currentMessages.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (chatProvider.currentMessages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun message',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Envoyez un message pour démarrer la conversation',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      reverse: true,
      itemCount: chatProvider.currentMessages.length,
      itemBuilder: (context, index) {
        final message = chatProvider.currentMessages[index];
        return MessageBubble(
          message: message,
          isFromCurrentUser: message.isFromCurrentUser,
          isAdmin: _isAdmin,
        );
      },
    );
  }

  Widget _buildAdminWarning() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.amber[100],
      child: Row(
        children: [
          const Icon(Icons.visibility, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'En tant qu\'admin, vous pouvez uniquement lire les messages',
              style: TextStyle(fontSize: 12, color: Colors.brown[800]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1 * 255),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Quick actions (for agent)
            if (_isAgent && widget.conversation.isActive)
              PopupMenuButton<String>(
                icon: const Icon(Icons.add_circle_outline),
                onSelected: _handleQuickAction,
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'visit',
                    child: Text('📅 Demander une visite'),
                  ),
                  const PopupMenuItem(
                    value: 'confirm',
                    child: Text('✅ Confirmer la propriété'),
                  ),
                ],
              ),
            
            Expanded(
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: _isAdmin 
                      ? 'Lecture seule - Vous ne pouvez pas répondre'
                      : 'Écrivez un message...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                ),
                maxLines: 3,
                enabled: !_isAdmin && widget.conversation.isActive,
              ),
            ),
            const SizedBox(width: 8),
            // Send button
            if (!_isAdmin && widget.conversation.isActive)
              IconButton(
                icon: const Icon(Icons.send),
                color: Theme.of(context).primaryColor,
                onPressed: _sendMessage,
              ),
          ],
        ),
      ),
    );
  }

  void _sendMessage() {
    final message = _messageController.text.trim();
    if (message.isEmpty || _isAdmin) return;

    context.read<ChatProvider>().sendMessage(
      conversationId: widget.conversation.id,
      message: message,
    );

    _messageController.clear();
    
    // Scroll to bottom
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleQuickAction(String value) {
    final property = widget.conversation.property;
    final propertyTitle = property?.title ?? 'cette propriété';

    switch (value) {
      case 'visit':
        context.read<ChatProvider>().sendVisitRequest(
          conversationId: widget.conversation.id,
          propertyTitle: propertyTitle,
        );
        break;
      case 'confirm':
        context.read<ChatProvider>().sendPropertyConfirmation(
          conversationId: widget.conversation.id,
          propertyTitle: propertyTitle,
        );
        break;
    }
  }

  void _confirmCloseConversation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Fermer la conversation'),
        content: const Text(
          'Êtes-vous sûr de vouloir fermer cette conversation ? '
          'Le client ne pourra plus envoyer de messages.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _closeConversation();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey,
              foregroundColor: Colors.white,
            ),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _closeConversation() async {
    final success = await context.read<ChatProvider>().closeConversation(
      widget.conversation.id,
    );
    
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Conversation fermée')),
      );
      Navigator.pop(context);
    }
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Voir la propriété'),
              onTap: () {
                Navigator.pop(context);
                // Navigate to property details
              },
            ),
            if (widget.conversation.property != null)
              ListTile(
                leading: const Icon(Icons.open_in_new),
                title: const Text('Ouvrir dans l\'application'),
                onTap: () {
                  Navigator.pop(context);
                  // Navigate to property
                },
              ),
          ],
        ),
      ),
    );
  }
}

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isFromCurrentUser;
  final bool isAdmin;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isFromCurrentUser,
    required this.isAdmin,
  });

  @override
  Widget build(BuildContext context) {
    final alignment = isFromCurrentUser 
        ? Alignment.centerRight 
        : Alignment.centerLeft;
    
    final backgroundColor = isFromCurrentUser
        ? Theme.of(context).primaryColor
        : Colors.white;
    
    final textColor = isFromCurrentUser ? Colors.white : Colors.black87;

    return Align(
      alignment: alignment,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: isFromCurrentUser
              ? const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(4),
                )
              : const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(4),
                  bottomRight: Radius.circular(16),
                ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sender name (for admin view)
            if (isAdmin && !isFromCurrentUser)
              Text(
                message.senderDisplayName,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[700],
                ),
              ),
            
            // Message type badge
            if (!message.isText)
              Container(
                margin: const EdgeInsets.only(bottom: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _getTypeColor(context, message.type).withValues(alpha: 0.2 * 255),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  message.typeDisplayText,
                  style: TextStyle(
                    fontSize: 10,
                    color: _getTypeColor(context, message.type),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            
            // Message text
            Text(
              message.message,
              style: TextStyle(
                color: textColor,
                fontSize: 14,
              ),
            ),
            
            // Time and read indicator
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('HH:mm').format(message.createdAt),
                  style: TextStyle(
                    color: isFromCurrentUser ? Colors.white70 : Colors.grey[500],
                    fontSize: 10,
                  ),
                ),
                if (isFromCurrentUser) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.isRead ? Icons.done_all : Icons.done,
                    size: 14,
                    color: message.isRead ? Colors.blueAccent : Colors.white70,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(BuildContext context, String type) {
    switch (type) {
      case 'visit_request':
        return Colors.blue;
      case 'property_confirmed':
        return Colors.green;
      case 'system':
        return Colors.orange;
      default:
        return Theme.of(context).primaryColor;
    }
  }
}

