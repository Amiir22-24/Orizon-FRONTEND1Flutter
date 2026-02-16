// lib/features/admin/screens/admin_all_conversations_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/providers/chat_provider.dart';
import '../../../core/models/conversation.dart';
import '../../../core/services/chat_service.dart';
import '../../chat/screens/chat_detail_screen.dart';

class AdminAllConversationsScreen extends StatefulWidget {
  const AdminAllConversationsScreen({super.key});

  @override
  State<AdminAllConversationsScreen> createState() => _AdminAllConversationsScreenState();
}

class _AdminAllConversationsScreenState extends State<AdminAllConversationsScreen>
    with SingleTickerProviderStateMixin {
  final ChatService _chatService = ChatService();
  final ScrollController _scrollController = ScrollController();
  List<Conversation> _conversations = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  
  // Filter state
  late TabController _tabController;
  int _currentTabIndex = 0;
  String _filterType = 'all'; // 'all', 'user_agent', 'user_owner'

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTabIndex = _tabController.index;
        _filterType = _getFilterType(_currentTabIndex);
        _currentPage = 1;
        _hasMore = true;
        _conversations = [];
      });
      _loadConversations();
    });
    _loadConversations();
    _scrollController.addListener(_scrollListener);
  }

  String _getFilterType(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return 'all';
      case 1:
        return 'user_agent';
      case 2:
        return 'user_owner';
      default:
        return 'all';
    }
  }

  void _scrollListener() {
    if (_scrollController.offset >= _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange &&
        _hasMore &&
        !_isLoading) {
      _currentPage++;
      _loadConversations(loadMore: true);
    }
  }

  Future<void> _loadConversations({bool loadMore = false}) async {
    if (_isLoading || (!loadMore && !_hasMore)) return;

    setState(() => _isLoading = true);

    try {
      final newConversations = await _chatService.getAllConversationsForAdmin(
        page: _currentPage,
      );

      setState(() {
        if (loadMore) {
          _conversations.addAll(newConversations);
        } else {
          _conversations = newConversations;
        }
        _hasMore = newConversations.length >= 20;
      });
    } catch (e) {
      debugPrint('Error loading conversations: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _navigateToConversation(Conversation conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatDetailScreen(conversation: conversation),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversations'),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _currentPage = 1;
                _hasMore = true;
                _conversations = [];
              });
              _loadConversations();
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight + 8),
          child: TabBar(
            controller: _tabController,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            isScrollable: isMobile,
            tabs: const [
              Tab(text: 'Toutes'),
              Tab(text: 'Client-Agent'),
              Tab(text: 'Client-Proprio'),
            ],
          ),
        ),
      ),
      body: Consumer<ChatProvider>(
        builder: (context, chatProvider, _) {
          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _currentPage = 1;
                _hasMore = true;
                _conversations = [];
              });
              await _loadConversations();
            },
            child: _isLoading && _conversations.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : _conversations.isEmpty
                    ? Center(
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
                              _getEmptyMessage(),
                              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _getEmptySubtitle(),
                              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: _conversations.length + (_hasMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= _conversations.length) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          final conversation = _conversations[index];
                          final isUserAgent = conversation.agentId != null;

                          return _ConversationCard(
                            conversation: conversation,
                            onTap: () => _navigateToConversation(conversation),
                            badgeType: isUserAgent ? 'agent' : 'owner',
                          );
                        },
                      ),
          );
        },
      ),
    );
  }

  String _getEmptyMessage() {
    switch (_filterType) {
      case 'user_agent':
        return 'Aucune conversation Client-Agent';
      case 'user_owner':
        return 'Aucune conversation Client-Propriétaire';
      default:
        return 'Aucune conversation';
    }
  }

  String _getEmptySubtitle() {
    switch (_filterType) {
      case 'user_agent':
        return 'Les conversations entre clients et agents apparaîtront ici';
      case 'user_owner':
        return 'Les conversations entre clients et propriétaires apparaîtront ici';
      default:
        return 'Les conversations de la plateforme apparaîtront ici';
    }
  }
}

class _ConversationCard extends StatelessWidget {
  final Conversation conversation;
  final VoidCallback onTap;
  final String badgeType; // 'agent' or 'owner'

  const _ConversationCard({
    required this.conversation,
    required this.onTap,
    required this.badgeType,
  });

  @override
  Widget build(BuildContext context) {
    final hasUnread = (conversation.unreadCount ?? 0) > 0;
    final badgeColor = badgeType == 'agent' ? Colors.blue : Colors.green;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: hasUnread ? 3 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: hasUnread ? BorderSide(color: badgeColor.withValues(alpha: 0.5 * 255), width: 1) : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with badges
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.1 * 255),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: badgeColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              badgeType == 'agent' ? Icons.business : Icons.account_balance,
                              size: 12,
                              color: badgeColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              badgeType == 'agent' ? 'Agent' : 'Propriétaire',
                              style: TextStyle(
                                color: badgeColor,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (conversation.isClosed) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Fermée',
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    conversation.formattedDate,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Property image and info
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Property image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: conversation.property?.mainPhotoUrl ?? '',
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
                        // Property title
                        Text(
                          conversation.property?.title ?? 'Propriété',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        // Client info
                        Row(
                          children: [
                            const Icon(Icons.person, size: 14, color: Colors.blue),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                conversation.clientName ?? 'Client',
                                style: TextStyle(
                                  color: hasUnread ? Colors.black : Colors.grey[700],
                                  fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        // Agent/Owner info
                        Row(
                          children: [
                            Icon(
                              badgeType == 'agent' ? Icons.badge : Icons.account_balance,
                              size: 14,
                              color: badgeColor,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                badgeType == 'agent'
                                    ? (conversation.agentName ?? 'Agent')
                                    : 'Propriétaire',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Unread badge
                  if (hasUnread)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${conversation.unreadCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              // Last message preview
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: hasUnread ? badgeColor.withValues(alpha: 0.05 * 255) : Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.chat_bubble_outline,
                      size: 16,
                      color: hasUnread ? badgeColor : Colors.grey[500],
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        conversation.lastMessage ?? 'Aucun message',
                        style: TextStyle(
                          color: hasUnread ? Colors.black : Colors.grey[600],
                          fontSize: 13,
                          fontWeight: hasUnread ? FontWeight.w500 : FontWeight.normal,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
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
}



