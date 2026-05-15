// lib/features/agent/screens/agent_occupancy_requests_screen.dart
//
// Écran pour que l'agent puisse valider ou refuser les demandes d'occupation

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/models/occupancy_request.dart';
import '../../../core/providers/occupancy_request_provider.dart';
import '../../../core/providers/auth_provider.dart';

class AgentOccupancyRequestsScreen extends StatefulWidget {
  const AgentOccupancyRequestsScreen({super.key});

  @override
  State<AgentOccupancyRequestsScreen> createState() => _AgentOccupancyRequestsScreenState();
}

class _AgentOccupancyRequestsScreenState extends State<AgentOccupancyRequestsScreen> {
  String _filter = 'pending'; // pending, all, approved, rejected

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRequests();
    });
  }

  void _loadRequests() {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.user?.id != null) {
      context.read<OccupancyRequestProvider>().loadAgentPendingRequests(
        agentId: authProvider.user!.id,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OccupancyRequestProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Demandes d\'Occupation'),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadRequests,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter tabs
          _buildFilterTabs(),
          
          // Content
          Expanded(
            child: _buildContent(provider),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildFilterChip('En attente', 'pending'),
          const SizedBox(width: 8),
          _buildFilterChip('Approuvées', 'approved'),
          const SizedBox(width: 8),
          _buildFilterChip('Refusées', 'rejected'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filter == value;
    return GestureDetector(
      onTap: () {
        setState(() => _filter = value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E88E5) : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildContent(OccupancyRequestProvider provider) {
    if (provider.isLoadingAgent) {
      return const Center(child: CircularProgressIndicator());
    }

    final filteredRequests = _filterRequests(provider.agentPendingRequests);

    if (filteredRequests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              _filter == 'pending'
                  ? 'Aucune demande en attente'
                  : 'Aucune ${_filter == 'approved' ? 'demande approuvée' : 'demande refusée'}',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadRequests(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredRequests.length,
        itemBuilder: (context, index) {
          final request = filteredRequests[index];
          return RequestCard(
            request: request,
            onApprove: () => _showApproveDialog(request),
            onReject: () => _showRejectDialog(request),
          );
        },
      ),
    );
  }

  List<OccupancyRequest> _filterRequests(List<OccupancyRequest> requests) {
    switch (_filter) {
      case 'approved':
        return requests.where((r) => r.isApproved || r.isPendingOwner).toList();
      case 'rejected':
        return requests.where((r) => r.isRejected).toList();
      default:
        return requests.where((r) => r.isPending).toList();
    }
  }

  void _showApproveDialog(OccupancyRequest request) {
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Approuver la demande'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Êtes-vous sûr de vouloir approuver cette demande d\'occupation ?',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optionnel)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _approveRequest(request, notesController.text);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Approuver'),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(OccupancyRequest request) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Refuser la demande'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Êtes-vous sûr de vouloir refuser cette demande ?',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Motif du refus *',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: reasonController.text.isEmpty
                ? null
                : () async {
                    Navigator.pop(context);
                    await _rejectRequest(request, reasonController.text);
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Refuser'),
          ),
        ],
      ),
    );
  }

  Future<void> _approveRequest(OccupancyRequest request, String notes) async {
    final provider = context.read<OccupancyRequestProvider>();
    
    final success = await provider.agentApproveRequest(request.id);
    
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Demande approuvée avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'Erreur lors de l\'approbation'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _rejectRequest(OccupancyRequest request, String reason) async {
    final provider = context.read<OccupancyRequestProvider>();
    
    final success = await provider.agentRejectRequest(request.id, reason);
    
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Demande refusée'),
            backgroundColor: Colors.orange,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'Erreur lors du refus'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

class RequestCard extends StatelessWidget {
  final OccupancyRequest request;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const RequestCard({
    super.key,
    required this.request,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E88E5).withValues(alpha: 0.1 * 255),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.home, color: Color(0xFF1E88E5)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.propertyTitle ?? 'Propriété',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '${request.propertyCity ?? ''}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                // Status badge
                _buildStatusBadge(),
              ],
            ),
            const SizedBox(height: 12),
            
            // Client info
            Row(
              children: [
                const Icon(Icons.person, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  request.clientName ?? 'Client',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.phone, size: 14, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  request.clientPhone ?? 'N/A',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  request.requestedAtFormatted,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
            
            // Price
            if (request.propertyPrice != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  request.formattedPrice,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.green,
                  ),
                ),
              ),
              
            // Contract
            if (request.contractUrl != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: SizedBox(
                   width: double.infinity,
                   child: OutlinedButton.icon(
                     onPressed: () => _viewContract(context, request.contractUrl!),
                     icon: const Icon(Icons.description, color: Color(0xFF1E88E5)),
                     label: const Text('Voir le contrat joint'),
                   ),
                ),
              ),
            
            // Action buttons (only for pending)
            if (request.isPending) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onReject,
                      icon: const Icon(Icons.close, color: Colors.red),
                      label: const Text('Refuser', style: TextStyle(color: Colors.red)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onApprove,
                      icon: const Icon(Icons.check),
                      label: const Text('Approuver'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _viewContract(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: const Text('Contrat d\'occupation'),
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.black),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                )
              ],
            ),
            Flexible(
              child: InteractiveViewer(
                child: url.startsWith('http')
                  ? Image.network(
                      url,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => 
                        const Padding(
                          padding: EdgeInsets.all(24.0),
                          child: Text('Impossible de charger l\'image du contrat.'),
                        ),
                    )
                  : const Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Text('Format de fichier non supporté pour l\'aperçu local.'),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color color;
    IconData icon;

    switch (request.status) {
      case 'pending_agent':
        color = Colors.orange;
        icon = Icons.hourglass_empty;
        break;
      case 'pending_owner':
        color = Colors.blue;
        icon = Icons.pending;
        break;
      case 'approved':
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case 'rejected':
        color = Colors.red;
        icon = Icons.cancel;
        break;
      default:
        color = Colors.grey;
        icon = Icons.help;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1 * 255),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            request.statusLabel,
            style: TextStyle(color: color, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
