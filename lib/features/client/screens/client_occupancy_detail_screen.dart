// lib/features/client/screens/client_occupancy_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/contract_provider.dart';
import '../../../core/providers/chat_provider.dart';
import '../../../core/models/contract.dart';
import '../../../core/models/conversation.dart';
import '../../chat/screens/chat_detail_screen.dart';
import '../../client/screens/client_transactions_screen.dart';
import '../../client/screens/client_receipts_screen.dart';

class ClientOccupancyDetailScreen extends StatefulWidget {
  final Contract contract;

  const ClientOccupancyDetailScreen({super.key, required this.contract});

  @override
  State<ClientOccupancyDetailScreen> createState() => _ClientOccupancyDetailScreenState();
}

class _ClientOccupancyDetailScreenState extends State<ClientOccupancyDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadConversations();
    });
  }

  Future<void> _loadConversations() async {
    final chatProvider = context.read<ChatProvider>();
    await chatProvider.fetchConversations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Occupation'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: _showMoreOptions,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header avec image de la propriété
            _buildPropertyHeader(),
            
            // Statut du contrat
            _buildContractStatus(),
            
            // Informations du contrat
            _buildContractInfo(),
            
            // Section des Actions de Chat
            _buildChatSection(),
            
            // Actions rapides
            _buildQuickActions(),
            
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyHeader() {
    return Stack(
      children: [
        Container(
          height: 200,
          width: double.infinity,
          color: Colors.grey[300],
          child: const Icon(Icons.home_work, size: 64, color: Colors.grey),
        ),
        // Overlay gradient
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.7 * 255),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Propriété #${widget.contract.propertyId}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 14, color: Colors.white70),
                    const SizedBox(width: 4),
                    const Text(
                      'Voir les détails dans le contrat',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContractStatus() {
    final status = widget.contract.status;
    Color statusColor;
    String statusText;

    switch (status) {
      case 'active':
        statusColor = Colors.green;
        statusText = 'Contrat Actif';
        break;
      case 'pending':
        statusColor = Colors.orange;
        statusText = 'En Attente de Validation';
        break;
      case 'expired':
        statusColor = Colors.red;
        statusText = 'Contrat Expiré';
        break;
      default:
        statusColor = Colors.grey;
        statusText = status;
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1 * 255),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withValues(alpha: 0.3 * 255)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              status == 'active' ? Icons.check_circle : Icons.pending,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
                if (widget.contract.endDate != null)
                  Text(
                    'Valide jusqu\'au ${DateFormat('dd/MM/yyyy', 'fr').format(widget.contract.endDate)}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContractInfo() {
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
              'Détails du Contrat',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(Icons.numbers, 'Numéro de contrat', widget.contract.contractNumber),
            _buildInfoRow(Icons.calendar_today, 'Date de début', DateFormat('dd/MM/yyyy', 'fr').format(widget.contract.startDate)),
            if (widget.contract.endDate != null)
              _buildInfoRow(Icons.event, 'Date de fin', DateFormat('dd/MM/yyyy', 'fr').format(widget.contract.endDate)),
            _buildInfoRow(Icons.payments, 'Loyer mensuel', '${widget.contract.amount.toStringAsFixed(0)} XOF'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Contacter',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Discutez avec l\'agent, le propriétaire ou l\'admin concernant votre occupation',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 16),
          
          // 3 Boutons de Chat
          Row(
            children: [
              Expanded(
                child: _buildChatButton(
                  icon: Icons.badge,
                  label: 'Agent',
                  color: Colors.teal,
                  onTap: () => _openChat('agent'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildChatButton(
                  icon: Icons.person,
                  label: 'Propriétaire',
                  color: Colors.blue,
                  onTap: () => _openChat('owner'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildChatButton(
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

  Widget _buildChatButton({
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
          const SizedBox(height: 4),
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
            
            // Effectuer un paiement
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
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ClientTransactionsScreen(),
                  ),
                );
              },
            ),
            
            const Divider(),
            
            // Voir les reçus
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
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ClientReceiptsScreen(),
                  ),
                );
              },
            ),
            
            const Divider(),
            
            // Voir le contrat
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
              subtitle: const Text('Détails complète'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: _viewContract,
            ),
          ],
        ),
      ),
    );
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
              leading: const Icon(Icons.print),
              title: const Text('Imprimer le contrat'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fonctionnalité d\'impression à implémenter')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Partager'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fonctionnalité de partage à implémenter')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Aide'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ouvrir l\'aide...')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openChat(String type) async {
    final chatProvider = context.read<ChatProvider>();
    final authProvider = context.read<AuthProvider>();
    
    // Créer une nouvelle conversation ou utiliser existante
    Conversation conversation;
    
    switch (type) {
      case 'agent':
        conversation = Conversation(
          id: 0,
          propertyId: widget.contract.propertyId,
          clientId: authProvider.user?.id ?? 0,
          agentId: widget.contract.agentId,
          status: 'active',
          clientName: authProvider.user?.firstName ?? 'Client',
          createdAt: DateTime.now(),
        );
        break;
      case 'owner':
        conversation = Conversation(
          id: 0,
          propertyId: widget.contract.propertyId,
          clientId: authProvider.user?.id ?? 0,
          status: 'active',
          clientName: authProvider.user?.firstName ?? 'Client',
          createdAt: DateTime.now(),
        );
        break;
      case 'admin':
      default:
        conversation = Conversation(
          id: 0,
          propertyId: widget.contract.propertyId,
          clientId: authProvider.user?.id ?? 0,
          adminId: 1,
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
          builder: (context) => ChatDetailScreen(
            conversation: conversation,
          ),
        ),
      );
    }
  }

  void _viewContract() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contrat d\'Occupation'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Numéro:', widget.contract.contractNumber),
              _buildDetailRow('Propriété ID:', widget.contract.propertyId.toString()),
              _buildDetailRow('Date début:', DateFormat('dd/MM/yyyy', 'fr').format(widget.contract.startDate)),
              if (widget.contract.endDate != null)
                _buildDetailRow('Date fin:', DateFormat('dd/MM/yyyy', 'fr').format(widget.contract.endDate)),
              _buildDetailRow('Loyer:', '${widget.contract.amount.toStringAsFixed(0)} XOF'),
              _buildDetailRow('Statut:', widget.contract.status),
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
}

