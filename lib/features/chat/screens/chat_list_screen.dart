// lib/features/chat/screens/chat_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/models/conversation.dart';
import '../../../core/providers/chat_provider.dart';
import '../../../core/providers/auth_provider.dart';
import 'chat_detail_screen.dart';

class ChatListScreen extends StatefulWidget {
  final bool showBackButton;

  const ChatListScreen({super.key, this.showBackButton = false});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  void _loadConversations() {
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();

    if (authProvider.user?.isAdmin == true) {
      chatProvider.fetchAdminConversations();
    } else if (authProvider.user?.isAgent == true) {
      chatProvider.fetchAgentConversations();
    } else {
      chatProvider.fetchConversations(status: _filter == 'all' ? null : _filter);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final chatProvider = context.watch<ChatProvider>();

    String title = 'Messages';
    if (authProvider.user?.isAdmin == true) {
      title = 'Toutes les Conversations';
    } else if (authProvider.user?.isAgent == true) {
      title = 'Conversations Clients';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: widget.showBackButton,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadConversations,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter tabs (only for non-admin)
          if (authProvider.user?.isAdmin != true)
            _buildFilterTabs(authProvider.user?.isAgent == true),
          
          // Chat list
          Expanded(
            child: _buildChatList(chatProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs(bool isAgent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _filter = 'all');
                context.read<ChatProvider>().fetchConversations(status: null);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: _filter == 'all' 
                      ? Theme.of(context).primaryColor 
                      : Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Tous',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _filter == 'all' ? Colors.white : Colors.black87,
                    fontWeight: _filter == 'all' ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _filter = 'active');
                context.read<ChatProvider>().fetchConversations(status: 'active');
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: _filter == 'active' 
                      ? Colors.green 
                      : Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Actives',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _filter == 'active' ? Colors.white : Colors.black87,
                    fontWeight: _filter == 'active' ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _filter = 'closed');
                context.read<ChatProvider>().fetchConversations(status: 'closed');
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: _filter == 'closed' 
                      ? Colors.grey[600] 
                      : Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Fermées',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _filter == 'closed' ? Colors.white : Colors.black87,
                    fontWeight: _filter == 'closed' ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatList(ChatProvider chatProvider) {
    if (chatProvider.isLoading && chatProvider.conversations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (chatProvider.conversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Aucune conversation',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Les messages apparaîtront ici',
              style: TextStyle(
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadConversations(),
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: chatProvider.conversations.length,
        itemBuilder: (context, index) {
          final conversation = chatProvider.conversations[index];
          return ChatConversationTile(
            conversation: conversation,
            onTap: () => _openConversation(conversation),
          );
        },
      ),
    );
  }

  void _openConversation(Conversation conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatDetailScreen(conversation: conversation),
      ),
    ).then((_) {
      // Refresh when returning
      _loadConversations();
    });
  }
}

class ChatConversationTile extends StatelessWidget {
  final Conversation conversation;
  final VoidCallback onTap;

  const ChatConversationTile({
    super.key,
    required this.conversation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isAdmin = authProvider.user?.isAdmin == true;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Avatar with property image or initials
              _buildAvatar(context, isAdmin),
              const SizedBox(width: 12),
              
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Name/Title and time
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _getDisplayName(isAdmin),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (conversation.lastMessageAt != null)
                          Text(
                            _formatTime(conversation.lastMessageAt!),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    
                    // Property title
                    Text(
                      conversation.property?.title ?? 'Propriété',
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).primaryColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    
                    // Last message
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            conversation.lastMessage ?? 'Pas de message',
                            style: TextStyle(
                              fontSize: 14,
                              color: conversation.hasUnread 
                                  ? Colors.black87 
                                  : Colors.grey[600],
                              fontWeight: conversation.hasUnread 
                                  ? FontWeight.w600 
                                  : FontWeight.normal,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (conversation.hasUnread)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${conversation.unreadCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(BuildContext context, bool isAdmin) {
    // If property has an image, show it
    if (conversation.property?.mainPhotoUrl.isNotEmpty == true) {
      return Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          image: DecorationImage(
            image: NetworkImage(conversation.property!.mainPhotoUrl),
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    // Otherwise show initials
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withValues(alpha: 0.1 * 255),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          _getInitials(isAdmin),
          style: TextStyle(
            color: Theme.of(context).primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
    );
  }

  String _getDisplayName(bool isAdmin) {
    if (isAdmin) {
      return conversation.clientName ?? 'Client';
    } else {
      return conversation.clientName ?? 'Client';
    }
  }

  String _getInitials(bool isAdmin) {
    final name = _getDisplayName(isAdmin);
    if (name.isEmpty) return '?';
    return name.substring(0, 1).toUpperCase();
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDay = DateTime(time.year, time.month, time.day);

    if (messageDay == today) {
      return DateFormat('HH:mm').format(time);
    } else if (messageDay == today.subtract(const Duration(days: 1))) {
      return 'Hier';
    } else {
      return DateFormat('dd/MM').format(time);
    }
  }
}



