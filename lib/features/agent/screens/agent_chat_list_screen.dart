// lib/features/agent/screens/agent_chat_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/chat_provider.dart';
import '../../../core/models/conversation.dart';
import '../../../core/providers/agent_provider.dart';
import '../../chat/screens/chat_detail_screen.dart';

class AgentChatListScreen extends StatefulWidget {
  const AgentChatListScreen({super.key});

  @override
  State<AgentChatListScreen> createState() => _AgentChatListScreenState();
}

class _AgentChatListScreenState extends State<AgentChatListScreen>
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
    final agentProvider = context.read<AgentProvider>();
    
    await chatProvider.fetchAgentConversations();
    await agentProvider.fetchAgentProperties();
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final agentProvider = context.watch<AgentProvider>();

    // Get list of client IDs who have occupied properties
    final occupiedClientIds = agentProvider.agentProperties
        .where((p) => p.isOccupied && p.occupiedByUserId != null)
        .map((p) => p.occupiedByUserId!)
        .toSet();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Conversations'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAllData,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight + 80),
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
                      label: 'Intéressés',
                      value: _getInterestedCount(chatProvider.conversations, occupiedClientIds).toString(),
                      color: Colors.blue[100]!,
                      textColor: Colors.blue[800]!,
                    ),
                    const SizedBox(width: 12),
                    _buildStatChip(
                      icon: Icons.home,
                      label: 'Occupés',
                      value: _getOccupiedCount(chatProvider.conversations, occupiedClientIds).toString(),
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
                tabs: [
                  Tab(
                    text: 'Intéressés',
                    icon: const Icon(Icons.chat_bubble_outline),
                  ),
                  Tab(
                    text: 'Occupés',
                    icon: const Icon(Icons.home),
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
          _buildConversationsList(
            chatProvider,
            showOccupied: false,
            occupiedClientIds: occupiedClientIds,
          ),
          _buildConversationsList(
            chatProvider,
            showOccupied: true,
            occupiedClientIds: occupiedClientIds,
          ),
        ],
      ),
    );
  }

  int _getInterestedCount(List<Conversation> conversations, Set<int> occupiedClientIds) {
    return conversations.where((c) => 
      c.clientId != null && !occupiedClientIds.contains(c.clientId)
    ).length;
  }

  int _getOccupiedCount(List<Conversation> conversations, Set<int> occupiedClientIds) {
    return conversations.where((c) => 
      c.clientId != null && occupiedClientIds.contains(c.clientId)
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2 * 255),
        borderRadius: BorderRadius.circular(20),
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
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: textColor ?? color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: (textColor ?? color).withValues(alpha: 0.8 * 255),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConversationsList(
    ChatProvider chatProvider, {
    required bool showOccupied,
    required Set<int> occupiedClientIds,
  }) {
    if (chatProvider.isLoading && chatProvider.conversations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Filter conversations based on occupied status
    final filteredConversations = chatProvider.conversations.where((c) {
      if (c.clientId == null) return false;
      final isOccupied = occupiedClientIds.contains(c.clientId);
      return showOccupied ? isOccupied : !isOccupied;
    }).toList();

    if (filteredConversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              showOccupied ? Icons.home : Icons.chat_bubble_outline,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              showOccupied 
                  ? 'Aucun client ayant occupé' 
                  : 'Aucun client intéressé',
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Group by date
    final groupedConversations = <String, List<Conversation>>{};
    for (final conversation in filteredConversations) {
      final dateKey = conversation.lastMessageAt != null
          ? DateFormat('yyyy-MM-dd').format(conversation.lastMessageAt!)
          : 'N/A';
      if (!groupedConversations.containsKey(dateKey)) {
        groupedConversations[dateKey] = [];
      }
      groupedConversations[dateKey]!.add(conversation);
    }

    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: groupedConversations.length,
        itemBuilder: (context, index) {
          final date = groupedConversations.keys.elementAt(index);
          final conversations = groupedConversations[date]!;
          
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _formatDate(date),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
              ),
              ...conversations.map((conversation) => AgentChatCard(
                conversation: conversation,
                onTap: () => _openChat(conversation),
              )),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  void _openChat(Conversation conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatDetailScreen(
          conversation: conversation,
        ),
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      
      if (DateFormat('yyyy-MM-dd').format(date) == DateFormat('yyyy-MM-dd').format(now)) {
        return 'Aujourd\'hui';
      }
      
      final yesterday = now.subtract(const Duration(days: 1));
      if (DateFormat('yyyy-MM-dd').format(date) == DateFormat('yyyy-MM-dd').format(yesterday)) {
        return 'Hier';
      }
      
      return DateFormat('EEEE d MMMM yyyy', 'fr').format(date);
    } catch (e) {
      return dateStr;
    }
  }
}

class AgentChatCard extends StatelessWidget {
  final Conversation conversation;
  final VoidCallback onTap;

  const AgentChatCard({
    super.key,
    required this.conversation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasUnread = (conversation.unreadCount ?? 0) > 0;
    final statusColor = conversation.status == 'active' ? Colors.green : Colors.grey;
    final clientName = conversation.clientName ?? 'Client';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar with client name
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1 * 255),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Center(
                  child: Text(
                    _getInitials(clientName),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            clientName,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: hasUnread ? FontWeight.bold : FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (conversation.lastMessageAt != null)
                          Text(
                            _formatTime(conversation.lastMessageAt!),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // Property info
                    if (conversation.property != null)
                      Row(
                        children: [
                          const Icon(Icons.home_work, size: 12, color: Colors.grey),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              conversation.property?.title ?? '',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 4),
                    // Last message preview
                    Row(
                      children: [
                        if (hasUnread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                          ),
                        if (hasUnread) const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            conversation.lastMessage ?? 'Aucun message',
                            style: TextStyle(
                              fontSize: 13,
                              color: hasUnread ? Colors.black : Colors.grey,
                              fontWeight: hasUnread ? FontWeight.w500 : FontWeight.normal,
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
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1 * 255),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      conversation.status == 'active' ? Icons.check_circle : Icons.cancel,
                      size: 12,
                      color: statusColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      conversation.status == 'active' ? 'Active' : 'Fermée',
                      style: TextStyle(
                        fontSize: 10,
                        color: statusColor,
                        fontWeight: FontWeight.bold,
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

  String _getInitials(String name) {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, 2).toUpperCase();
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}min';
    } else if (difference.inHours < 24) {
      return DateFormat('HH:mm').format(dateTime);
    } else if (difference.inDays < 7) {
      return DateFormat('EEE', 'fr').format(dateTime);
    } else {
      return DateFormat('dd/MM', 'fr').format(dateTime);
    }
  }
}

