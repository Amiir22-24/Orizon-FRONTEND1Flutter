// lib/features/client/screens/client_occupancy_chat_screen.dart
//
// Post-occupancy chat screen
// After validating property occupation, client can chat with:
// - Agent
// - Owner
// - Admin

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/contract_provider.dart';
import '../../../core/providers/chat_provider.dart';
import '../../../core/models/contract.dart';
import '../../../core/models/conversation.dart';
import '../../chat/screens/chat_detail_screen.dart';

class ClientOccupancyChatScreen extends StatefulWidget {
  const ClientOccupancyChatScreen({super.key});

  @override
  State<ClientOccupancyChatScreen> createState() => _ClientOccupancyChatScreenState();
}

class _ClientOccupancyChatScreenState extends State<ClientOccupancyChatScreen> {
  Contract? _activeContract;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _findActiveContract();
    });
  }

  void _findActiveContract() {
    final authProvider = context.read<AuthProvider>();
    final contractProvider = context.read<ContractProvider>();
    
    final userId = authProvider.user?.id ?? 0;
    
    // Find contract where tenantBuyerId matches current user (active contract)
    final contract = contractProvider.contracts.firstWhere(
      (c) => c.tenantBuyerId == userId && c.status == 'active',
      orElse: () => Contract(
        id: 0,
        contractNumber: '',
        propertyId: 0,
        ownerId: 0,
        tenantBuyerId: 0,
        agentId: 0,
        contractType: '',
        amount: 0,
        deposit: 0,
        commissionAmount: 0,
        startDate: DateTime.now(),
        endDate: DateTime.now(),
        status: '',
      ),
    );
    
    if (contract.id != 0) {
      setState(() => _activeContract = contract);
    }
  }

  @override
  Widget build(BuildContext context) {
    final contractProvider = context.watch<ContractProvider>();
    
    if (_activeContract == null) {
      return _buildNoOccupancyState();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Occupation'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showContractInfo,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Contract summary header
            _buildContractHeader(),
            
            const SizedBox(height: 24),
            
            // Chat options
            _buildChatOptions(),
            
            const SizedBox(height: 24),
            
            // Quick actions
            _buildQuickActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildNoOccupancyState() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Occupation'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.home,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucune occupation active',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Vous n\'avez pas de propriété occupée',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContractHeader() {
    if (_activeContract == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2E7D32).withValues(alpha: 0.3 * 255),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2 * 255),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.home,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Propriété Occupée',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'Contrat #${_activeContract!.contractNumber}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2 * 255),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'CONTRAT ACTIF',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Loyer mensuel',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Text(
                    '${_activeContract!.amount.toStringAsFixed(0)} XOF',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Jusqu\'au',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Text(
                    DateFormat('dd/MM/yyyy', 'fr').format(_activeContract!.endDate),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChatOptions() {
    if (_activeContract == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 12),
            child: Text(
              'Contacter',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Text(
            'Discutez avec l\'agent, le propriétaire ou l\'admin concernant votre occupation',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 16),
          
          // Three chat buttons
          Row(
            children: [
              Expanded(
                child: _buildChatOptionButton(
                  icon: Icons.badge,
                  label: 'Agent',
                  color: Colors.teal,
                  onTap: () => _openChat('agent'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildChatOptionButton(
                  icon: Icons.person,
                  label: 'Propriétaire',
                  color: Colors.blue,
                  onTap: () => _openChat('owner'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildChatOptionButton(
                  icon: Icons.admin_panel_settings,
                  label: 'Admin',
                  color: Colors.purple,
                  onTap: () => _openChat('admin'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChatOptionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.1 * 255),
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color.withValues(alpha: 0.3 * 255)),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Actions Rapides',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1 * 255),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.payment, color: Colors.green),
              ),
              title: const Text('Effectuer un paiement'),
              subtitle: const Text('Flooz ou Tmoney'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                // Navigate to transactions
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text(' redirection vers Transactions...')),
                );
              },
            ),
            
            const Divider(),
            
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1 * 255),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.receipt, color: Colors.blue),
              ),
              title: const Text('Voir mes reçus'),
              subtitle: const Text('Historique des paiements'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                // Navigate to receipts
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text(' redirection vers Reçus...')),
                );
              },
            ),
            
            const Divider(),
            
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1 * 255),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.description, color: Colors.orange),
              ),
              title: const Text('Voir le contrat'),
              subtitle: const Text('Détails complets'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: _viewContract,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openChat(String type) async {
    if (_activeContract == null) return;

    final chatProvider = context.read<ChatProvider>();
    final authProvider = context.read<AuthProvider>();
    
    Conversation conversation;
    
    switch (type) {
      case 'agent':
        conversation = Conversation(
          id: 0,
          propertyId: _activeContract!.propertyId,
          clientId: authProvider.user?.id ?? 0,
          agentId: _activeContract!.agentId,
          status: 'active',
          clientName: authProvider.user?.firstName ?? 'Client',
          createdAt: DateTime.now(),
        );
        break;
      case 'owner':
        // Note: Conversation model doesn't have ownerId, use agentId as fallback
        conversation = Conversation(
          id: 0,
          propertyId: _activeContract!.propertyId,
          clientId: authProvider.user?.id ?? 0,
          agentId: _activeContract!.agentId, // Fallback to agent
          status: 'active',
          clientName: authProvider.user?.firstName ?? 'Client',
          createdAt: DateTime.now(),
        );
        break;
      case 'admin':
      default:
        conversation = Conversation(
          id: 0,
          propertyId: _activeContract!.propertyId,
          clientId: authProvider.user?.id ?? 0,
          adminId: 1, // Default admin
          status: 'active',
          clientName: authProvider.user?.firstName ?? 'Client',
          createdAt: DateTime.now(),
        );
        break;
    }
    
    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatDetailScreen(conversation: conversation),
        ),
      );
    }
  }

  void _showContractInfo() {
    if (_activeContract == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Détails du Contrat'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Numéro:', _activeContract!.contractNumber),
              _buildDetailRow('Propriété ID:', _activeContract!.propertyId.toString()),
              _buildDetailRow('Date début:', DateFormat('dd/MM/yyyy', 'fr').format(_activeContract!.startDate)),
              _buildDetailRow('Date fin:', DateFormat('dd/MM/yyyy', 'fr').format(_activeContract!.endDate)),
              _buildDetailRow('Loyer:', '${_activeContract!.amount.toStringAsFixed(0)} XOF'),
              _buildDetailRow('Statut:', _activeContract!.status),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _viewContract() {
    if (_activeContract == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contrat d\'Occupation'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Numéro:', _activeContract!.contractNumber),
              _buildDetailRow('Propriété ID:', _activeContract!.propertyId.toString()),
              _buildDetailRow('Date début:', DateFormat('dd/MM/yyyy', 'fr').format(_activeContract!.startDate)),
              _buildDetailRow('Date fin:', DateFormat('dd/MM/yyyy', 'fr').format(_activeContract!.endDate)),
              _buildDetailRow('Loyer:', '${_activeContract!.amount.toStringAsFixed(0)} XOF'),
              _buildDetailRow('Statut:', _activeContract!.status),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Téléchargement du contrat...')),
              );
            },
            icon: const Icon(Icons.download),
            label: const Text('PDF'),
          ),
        ],
      ),
    );
  }
}

