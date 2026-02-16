// lib/features/agent/screens/agent_discussions_screen.dart
//
// Discussions section for agents - Single list showing all conversations
// Shows all conversations with clients (both active and closed)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/chat_provider.dart';
import '../../../core/providers/agent_provider.dart';
import '../../../core/models/conversation.dart';
import '../../chat/screens/chat_detail_screen.dart';

class AgentDiscussionsScreen extends StatefulWidget {
  const AgentDiscussionsScreen({super.key});

  @override
  State<AgentDiscussionsScreen> createState() => _AgentDiscussionsScreenState();
}

class _AgentDiscussionsScreenState extends State<AgentDiscussionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) { _loadAllData(); });
  }

  Future<void> _loadAllData() async {
    final chatProvider = context.read<ChatProvider>();
    final agentProvider = context.read<AgentProvider>();
    await agentProvider.fetchAgentProperties();
    await chatProvider.fetchAgentConversations();
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final agentProvider = context.watch<AgentProvider>();
    final agentPropertyIds = agentProvider.agentProperties.map((p) => p.id).toSet();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54),
        foregroundColor: Colors.white,
        title: const Text('Mes Discussions'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadAllData),
        ],
      ),
      body: _buildDiscussions(chatProvider, agentPropertyIds),
    );
  }

  Widget _buildDiscussions(ChatProvider chatProvider, Set<int> agentPropertyIds) {
    if (chatProvider.isLoading && chatProvider.conversations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Show ALL conversations (both active and closed) - no filtering by status
    final conversations = chatProvider.conversations.where((c) => 
      c.propertyId != null && 
      agentPropertyIds.contains(c.propertyId) &&
      c.clientId != null
    ).toList();

    // Sort by last message time (most recent first)
    conversations.sort((a, b) {
      final aTime = a.lastMessageAt ?? a.createdAt;
      final bTime = b.lastMessageAt ?? b.createdAt;
      return bTime.compareTo(aTime);
    });

    if (conversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text('Aucune discussion', style: TextStyle(fontSize: 18, color: Colors.grey)),
            const SizedBox(height: 8),
            const Text('Les clients vous contacteront ici', 
              style: TextStyle(fontSize: 14, color: Colors.grey), textAlign: TextAlign.center),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: conversations.length,
        itemBuilder: (context, index) {
          final conversation = conversations[index];
          return _DiscussionTile(
            conversation: conversation,
            onTap: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (context) => ChatDetailScreen(conversation: conversation),
              )).then((_) => _loadAllData());
            },
          );
        },
      ),
    );
  }
}

class _DiscussionTile extends StatelessWidget {
  final Conversation conversation;
  final VoidCallback onTap;

  const _DiscussionTile({required this.conversation, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasUnread = (conversation.unreadCount ?? 0) > 0;
    final isActive = conversation.status == 'active';
    final clientName = conversation.clientName ?? 'Client';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFFF9800), Color(0xFFF57C00)]),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Center(child: Text(
                  clientName.isNotEmpty ? clientName[0].toUpperCase() : 'C',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(clientName,
                          style: TextStyle(fontWeight: hasUnread ? FontWeight.bold : FontWeight.w600, fontSize: 15),
                          maxLines: 1, overflow: TextOverflow.ellipsis)),
                        if (conversation.lastMessageAt != null)
                          Text(_formatTime(conversation.lastMessageAt!),
                            style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (conversation.property != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.home, size: 12, color: Colors.green),
                            const SizedBox(width: 4),
                            Flexible(child: Text(conversation.property!.title,
                              style: const TextStyle(fontSize: 12, color: Colors.green),
                              maxLines: 1, overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(child: Text(conversation.lastMessage ?? 'Pas de message',
                          style: TextStyle(fontSize: 14, color: hasUnread ? Colors.black87 : Colors.grey[600],
                            fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal),
                          maxLines: 1, overflow: TextOverflow.ellipsis)),
                        if (hasUnread) Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                          child: Text('${conversation.unreadCount}',
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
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

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDay = DateTime(time.year, time.month, time.day);
    if (messageDay == today) return DateFormat('HH:mm').format(time);
    if (messageDay == today.subtract(const Duration(days: 1))) return 'Hier';
    return DateFormat('dd/MM').format(time);
  }
}
