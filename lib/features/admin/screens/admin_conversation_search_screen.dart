// lib/features/admin/screens/admin_conversation_search_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/providers/chat_provider.dart';
import '../../../core/models/conversation.dart';
import '../../chat/screens/chat_detail_screen.dart';

class AdminConversationSearchScreen extends StatefulWidget {
  const AdminConversationSearchScreen({super.key});

  @override
  State<AdminConversationSearchScreen> createState() => _AdminConversationSearchScreenState();
}

class _AdminConversationSearchScreenState extends State<AdminConversationSearchScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  List<Conversation> _searchResults = [];
  bool _isSearching = false;
  String? _searchQuery;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      _filterConversations();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversations'),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<ChatProvider>().fetchAdminConversations(),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight + 60),
          child: Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Rechercher par nom...',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              _searchController.clear();
                              _clearSearch();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onChanged: _onSearchChanged,
                  onSubmitted: (_) => _performSearch(),
                ),
              ),
              // Filter tabs
              TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                isScrollable: true,
                tabs: const [
                  Tab(text: 'Toutes'),
                  Tab(text: 'Client-Agent'),
                  Tab(text: 'Client-Proprio'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: Consumer<ChatProvider>(
        builder: (context, chatProvider, _) {
          if (_isSearching) {
            return _buildSearchResults();
          }

          if (chatProvider.isLoading && chatProvider.conversations.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (chatProvider.conversations.isEmpty) {
            return _buildEmptyState();
          }

          final filteredConversations = _filterByTab(chatProvider.conversations);

          return RefreshIndicator(
            onRefresh: () => chatProvider.fetchAdminConversations(),
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: filteredConversations.length,
              itemBuilder: (context, index) {
                final conversation = filteredConversations[index];
                final isUserAgent = conversation.agentId != null;
                return _buildConversationCard(
                  conversation: conversation,
                  badgeType: isUserAgent ? 'agent' : 'owner',
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _onSearchChanged(String value) {
    if (value.isEmpty) {
      _clearSearch();
    }
  }

  void _clearSearch() {
    setState(() {
      _searchQuery = null;
      _searchResults = [];
      _isSearching = false;
    });
  }

  void _performSearch() {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _searchQuery = query;
      _isSearching = true;
    });

    // Filter existing conversations
    final chatProvider = context.read<ChatProvider>();
    final allConversations = chatProvider.conversations;

    _searchResults = allConversations.where((conv) {
      final clientName = conv.clientName?.toLowerCase() ?? '';
      final agentName = conv.agentName?.toLowerCase() ?? '';
      final propertyTitle = conv.property?.title?.toLowerCase() ?? '';
      final queryLower = query.toLowerCase();

      return clientName.contains(queryLower) ||
          agentName.contains(queryLower) ||
          propertyTitle.contains(queryLower);
    }).toList();

    _filterConversations();
  }

  List<Conversation> _filterByTab(List<Conversation> conversations) {
    final tabIndex = _tabController.index;

    if (tabIndex == 0) return conversations;
    if (tabIndex == 1) {
      return conversations.where((c) => c.agentId != null).toList();
    }
    if (tabIndex == 2) {
      return conversations.where((c) => c.agentId == null).toList();
    }

    return conversations;
  }

  void _filterConversations() {
    if (_isSearching) {
      final filtered = _filterByTab(_searchResults);
      setState(() => _searchResults = filtered);
    }
  }

  Widget _buildSearchResults() {
    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun résultat pour "$_searchQuery"',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final conversation = _searchResults[index];
        final isUserAgent = conversation.agentId != null;
        return _buildConversationCard(
          conversation: conversation,
          badgeType: isUserAgent ? 'agent' : 'owner',
        );
      },
    );
  }

  Widget _buildEmptyState() {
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
          const Text(
            'Aucune conversation',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text(
            'Les conversations de la plateforme apparaîtront ici',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildConversationCard({
    required Conversation conversation,
    required String badgeType,
  }) {
    final hasUnread = (conversation.unreadCount ?? 0) > 0;
    final badgeColor = badgeType == 'agent' ? Colors.blue : Colors.green;

    return Card(
      elevation: hasUnread ? 3 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: hasUnread 
            ? BorderSide(color: badgeColor.withValues(alpha: 0.5 * 255), width: 1) 
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: () => _openConversation(conversation),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with badges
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
                          badgeType == 'agent' ? 'Agent' : 'Proprio',
                          style: TextStyle(
                            color: badgeColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  if (conversation.isClosed)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Fermée',
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Property image
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: conversation.property?.mainPhotoUrl ?? '',
                  width: double.infinity,
                  height: 60,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    width: double.infinity,
                    height: 60,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image),
                  ),
                  errorWidget: (context, url, error) => Container(
                    width: double.infinity,
                    height: 60,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              
              // Property title
              Text(
                conversation.property?.title ?? 'Propriété',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              
              // Client name
              Row(
                children: [
                  const Icon(Icons.person, size: 12, color: Colors.blue),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      conversation.clientName ?? 'Client',
                      style: TextStyle(
                        color: hasUnread ? Colors.black : Colors.grey[700],
                        fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              
              // Agent/Owner name
              Row(
                children: [
                  Icon(
                    badgeType == 'agent' ? Icons.badge : Icons.account_balance,
                    size: 12,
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
                        fontSize: 10,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              
              const Spacer(),
              
              // Last message preview
              if (conversation.lastMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  conversation.lastMessage!,
                  style: TextStyle(
                    color: hasUnread ? Colors.black : Colors.grey[600],
                    fontSize: 10,
                    fontWeight: hasUnread ? FontWeight.w500 : FontWeight.normal,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              
              // Date and unread badge
              Row(
                children: [
                  if (conversation.lastMessageAt != null)
                    Text(
                      conversation.formattedDate,
                      style: TextStyle(
                        fontSize: 9,
                        color: Colors.grey[500],
                      ),
                    ),
                  const Spacer(),
                  if (hasUnread)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${conversation.unreadCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openConversation(Conversation conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatDetailScreen(conversation: conversation),
      ),
    );
  }
}

