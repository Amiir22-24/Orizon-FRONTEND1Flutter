// lib/features/owner/screens/owner_chat_list_screen.dart
//
// Discussions section for owners - Style WhatsApp
// Two tabs: Discussions avec les Agents / Discussions avec les Occupants
// Each discussion shows appropriate details

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/chat_provider.dart';
import '../../../core/providers/owner_provider.dart';
import '../../../core/models/conversation.dart';
import '../../chat/screens/chat_detail_screen.dart';

class OwnerChatListScreen extends StatefulWidget {
  const OwnerChatListScreen({super.key});

  @override
  State<OwnerChatListScreen> createState() => _OwnerChatListScreenState();
}

class _OwnerChatListScreenState extends State<OwnerChatListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTabIndex = _tabController.index;
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAllData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    final chatProvider = context.read<ChatProvider>();
    final ownerProvider = context.read<OwnerProvider>();
    
    await ownerProvider.fetchOwnerProperties();
    await chatProvider.fetchConversations();
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final ownerProvider = context.watch<OwnerProvider>();

    // Get property IDs owned by this owner
    final ownedPropertyIds = ownerProvider.ownerProperties
        .map((p) => p.id)
        .toSet();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54), // WhatsApp green
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2 * 255),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.chat, size: 24),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mes Discussions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Avec mes contacts',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAllData,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight + 60),
          child: Column(
            children: [
              // Stats row
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    _buildStatChip(
                      icon: Icons.chat,
                      label: 'Total',
                      value: chatProvider.conversations.length.toString(),
                      color: Colors.white.withValues(alpha: 0.9 * 255),
                    ),
                    const SizedBox(width: 12),
                    _buildStatChip(
                      icon: Icons.mark_chat_unread,
                      label: 'Non lues',
                      value: chatProvider.totalUnreadCount.toString(),
                      color: Colors.orange[100]!,
                      textColor: Colors.orange[800]!,
                    ),
                    const SizedBox(width: 12),
                    _buildStatChip(
                      icon: Icons.person,
                      label: 'Agents',
                      value: _getAgentConversationsCount(chatProvider.conversations, ownedPropertyIds).toString(),
                      color: Colors.blue[100]!,
                      textColor: Colors.blue[800]!,
                    ),
                    const SizedBox(width: 12),
                    _buildStatChip(
                      icon: Icons.people,
                      label: 'Occupants',
                      value: _getOccupantConversationsCount(chatProvider.conversations, ownedPropertyIds).toString(),
                      color: Colors.green[100]!,
                      textColor: Colors.green[800]!,
                    ),
                  ],
                ),
              ),
              // TabBar
              TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                tabs: const [
                  Tab(
                    text: 'Agents',
                    icon: Icon(Icons.person_outline),
                  ),
                  Tab(
                    text: 'Occupants',
                    icon: Icon(Icons.people),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAgentDiscussions(chatProvider, ownedPropertyIds),
          _buildOccupantDiscussions(chatProvider, ownedPropertyIds),
        ],
      ),
    );
  }

  int _getAgentConversationsCount(List<Conversation> conversations, Set<int> ownedPropertyIds) {
    return conversations.where((c) => 
      c.propertyId != null && 
      ownedPropertyIds.contains(c.propertyId) &&
      c.agentId != null
    ).length;
  }

  int _getOccupantConversationsCount(List<Conversation> conversations, Set<int> ownedPropertyIds) {
    return conversations.where((c) => 
      c.propertyId != null && 
      ownedPropertyIds.contains(c.propertyId) &&
      c.clientId != null
    ).length;
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    Color? textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2 * 255),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3 * 255)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor ?? color),
          const SizedBox(width: 4),
          Text(
            '$value ',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: textColor ?? color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: (textColor ?? color).withValues(alpha: 0.8 * 255),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgentDiscussions(ChatProvider chatProvider, Set<int> ownedPropertyIds) {
    if (chatProvider.isLoading && chatProvider.conversations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Filter conversations with agents for owned properties
    final agentConversations = chatProvider.conversations.where((c) => 
      c.propertyId != null && 
      ownedPropertyIds.contains(c.propertyId) &&
      c.agentId != null
    ).toList();

    if (agentConversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucune discussion avec les agents',
              style: TextStyle(fontSize: 18, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Les agents qui gèrent vos propriétés pourront vous contacter ici',
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: agentConversations.length,
        itemBuilder: (context, index) {
          final conversation = agentConversations[index];
          return OwnerAgentDiscussionTile(
            conversation: conversation,
            onTap: () => _openConversation(conversation),
          );
        },
      ),
    );
  }

  Widget _buildOccupantDiscussions(ChatProvider chatProvider, Set<int> ownedPropertyIds) {
    if (chatProvider.isLoading && chatProvider.conversations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Filter conversations with occupants for owned properties
    final occupantConversations = chatProvider.conversations.where((c) => 
      c.propertyId != null && 
      ownedPropertyIds.contains(c.propertyId) &&
      c.clientId != null
    ).toList();

    if (occupantConversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucune discussion avec les occupants',
              style: TextStyle(fontSize: 18, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Les occupants de vos propriétés pourront vous contacter ici',
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: occupantConversations.length,
        itemBuilder: (context, index) {
          final conversation = occupantConversations[index];
          return OwnerOccupantDiscussionTile(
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
      _loadAllData();
    });
  }
}

/// Discussion tile for agent conversations
class OwnerAgentDiscussionTile extends StatelessWidget {
  final Conversation conversation;
  final VoidCallback onTap;

  const OwnerAgentDiscussionTile({
    super.key,
    required this.conversation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasUnread = (conversation.unreadCount ?? 0) > 0;
    final agentName = conversation.agentName ?? 'Agent';
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Agent avatar
              _buildAgentAvatar(),
              const SizedBox(width: 12),
              
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Agent name and time
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Agent $agentName',
                            style: TextStyle(
                              fontWeight: hasUnread ? FontWeight.bold : FontWeight.w600,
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
                    
                    // Agent Matricule badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.1 * 255),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.badge, size: 12, color: Colors.blue),
                          const SizedBox(width: 4),
                          Text(
                            'Matricule: ${conversation.agentId ?? 'N/A'}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.blue,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    
                    // Property details
                    if (conversation.property != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1 * 255),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.home, size: 12, color: Colors.green),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                conversation.property!.title,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.green,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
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
                              color: hasUnread ? Colors.black87 : Colors.grey[600],
                              fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (hasUnread)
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

  Widget _buildAgentAvatar() {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Center(
        child: Text(
          (conversation.agentName?.substring(0, 1) ?? 'A').toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
    );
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

/// Discussion tile for occupant conversations
class OwnerOccupantDiscussionTile extends StatelessWidget {
  final Conversation conversation;
  final VoidCallback onTap;

  const OwnerOccupantDiscussionTile({
    super.key,
    required this.conversation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasUnread = (conversation.unreadCount ?? 0) > 0;
    final clientName = conversation.clientName ?? 'Occupant';
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Occupant avatar
              _buildOccupantAvatar(),
              const SizedBox(width: 12),
              
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Occupant name and time
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            clientName,
                            style: TextStyle(
                              fontWeight: hasUnread ? FontWeight.bold : FontWeight.w600,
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
                    
                    // Occupant badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1 * 255),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.person, size: 12, color: Colors.orange),
                          const SizedBox(width: 4),
                          const Text(
                            'Occupant',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.orange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    
                    // Property details - showing occupied property
                    if (conversation.property != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.purple.withValues(alpha: 0.1 * 255),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.home, size: 12, color: Colors.purple),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                conversation.property!.title,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.purple,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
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
                              color: hasUnread ? Colors.black87 : Colors.grey[600],
                              fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (hasUnread)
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

  Widget _buildOccupantAvatar() {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF9800), Color(0xFFF57C00)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Center(
        child: Text(
          (conversation.clientName?.substring(0, 1) ?? 'O').toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
    );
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

