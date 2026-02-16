import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/admin_provider.dart';
import '../../../core/services/admin_service.dart';
import '../../../core/models/user.dart';

class AdminValidationsScreen extends StatefulWidget {
  final String? initialTab;
  
  const AdminValidationsScreen({super.key, this.initialTab});

  @override
  State<AdminValidationsScreen> createState() => _AdminValidationsScreenState();
}

class _AdminValidationsScreenState extends State<AdminValidationsScreen> {
  final AdminService _adminService = AdminService();
  final TextEditingController _rejectReasonController = TextEditingController();
  String _pendingRejectType = '';
  String _pendingRejectName = '';
  int _pendingRejectId = 0;
  String _pendingRejectEntity = '';
  
  // Scroll controllers for each section
  final ScrollController _agentsScrollController = ScrollController();
  final ScrollController _ownersScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAllData();
      _scrollToInitialTab();
    });
  }

  void _scrollToInitialTab() {
    if (widget.initialTab == null) return;
    
    Future.delayed(const Duration(milliseconds: 500), () {
      switch (widget.initialTab) {
        case 'agents':
          _agentsScrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
          break;
        case 'owners':
          _ownersScrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
          break;
      }
    });
  }

  Future<void> _loadAllData() async {
    final adminProvider = context.read<AdminProvider>();
    await adminProvider.fetchPendingValidations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Validations en Attente',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadAllData(),
          ),
        ],
      ),
      body: Consumer<AdminProvider>(
        builder: (context, adminProvider, _) {
          if (adminProvider.isLoading && adminProvider.pendingAgents.isEmpty && adminProvider.pendingOwners.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: () => _loadAllData(),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section Agents
                  _buildSectionHeader(
                    'Agents',
                    adminProvider.pendingAgents.length,
                    Icons.business,
                    const Color(0xFFFF9800),
                    scrollController: _agentsScrollController,
                  ),
                  if (adminProvider.pendingAgents.isEmpty)
                    _buildEmptySection('Aucun agent en attente de validation')
                  else
                    ...adminProvider.pendingAgents.map((agent) => 
                      _buildAgentCard(agent, adminProvider)
                    ).toList(),

                  const SizedBox(height: 24),

                  // Section Propriétaires
                  _buildSectionHeader(
                    'Propriétaires',
                    adminProvider.pendingOwners.length,
                    Icons.account_balance,
                    const Color(0xFF9C27B0),
                    scrollController: _ownersScrollController,
                  ),
                  if (adminProvider.pendingOwners.isEmpty)
                    _buildEmptySection('Aucun propriétaire en attente de validation')
                  else
                    ...adminProvider.pendingOwners.map((owner) => 
                      _buildOwnerCard(owner, adminProvider)
                    ).toList(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, int count, IconData icon, Color color, {ScrollController? scrollController}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withValues(alpha: 0.7 * 255)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25 * 255),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptySection(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Icon(Icons.check_circle_outline, size: 40, color: Colors.grey.shade400),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAgentCard(User agent, AdminProvider adminProvider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: const Color(0xFFFF9800).withValues(alpha: 0.1 * 255),
                  child: Text(
                    (agent.firstName?[0] ?? 'A').toUpperCase(),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFF9800),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${agent.firstName ?? ''} ${agent.lastName ?? ''}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        agent.email,
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                      Text(
                        agent.phone ?? 'Téléphone non fourni',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (agent.agentProfile != null) ...[
              const Divider(height: 20),
              _buildInfoRow('Matricule', agent.agentProfile!.registrationNumber.isEmpty 
                ? 'Non défini' : agent.agentProfile!.registrationNumber),
              _buildInfoRow('Commission', '${agent.agentProfile!.commissionRate.toStringAsFixed(2)}%'),
              if (agent.agentProfile!.territories.isNotEmpty)
                _buildInfoRow('Territoires', agent.agentProfile!.territories.join(', ')),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _validateAgent(agent.id, adminProvider),
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Valider'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showRejectDialog(
                      context, 'Agent', '${agent.firstName} ${agent.lastName}',
                      agent.id, 'agent',
                    ),
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Rejeter'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOwnerCard(User owner, AdminProvider adminProvider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: const Color(0xFF9C27B0).withValues(alpha: 0.1 * 255),
                  child: Text(
                    (owner.firstName?[0] ?? 'P').toUpperCase(),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF9C27B0),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${owner.firstName ?? ''} ${owner.lastName ?? ''}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        owner.email,
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                      Text(
                        owner.phone ?? 'Téléphone non fourni',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF9C27B0).withValues(alpha: 0.1 * 255),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Propriétaire',
                    style: TextStyle(
                      color: Color(0xFF9C27B0),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (owner.ownerProfile != null) ...[
              const Divider(height: 20),
              _buildInfoRow('Type', owner.ownerProfile!.ownerType == 'company' 
                ? 'Entreprise' : 'Particulier'),
              _buildInfoRow('Statut', owner.ownerProfile!.validationStatus),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _validateOwner(owner.id, adminProvider),
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Valider'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showRejectDialog(
                      context, 'Propriétaire', '${owner.firstName} ${owner.lastName}',
                      owner.id, 'owner',
                    ),
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Rejeter'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
        Expanded(
          child: Text(
            value,
            style: TextStyle(color: Colors.grey[600]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _validateAgent(int agentId, AdminProvider adminProvider) async {
    final success = await adminProvider.validateAgent(agentId);
    if (mounted) {
      _showResultSnackBar(success, 'Agent validé avec succès', 'Erreur lors de la validation');
    }
  }

  void _rejectAgent(int agentId, AdminProvider adminProvider) async {
    final notes = _rejectReasonController.text.trim();
    final success = await adminProvider.rejectAgent(agentId, notes: notes.isNotEmpty ? notes : null);
    if (mounted) {
      _showResultSnackBar(success, 'Agent rejeté avec succès', 'Erreur lors du rejet');
    }
  }

  void _validateOwner(int ownerId, AdminProvider adminProvider) async {
    final success = await adminProvider.validateOwner(ownerId);
    if (mounted) {
      _showResultSnackBar(success, 'Propriétaire validé avec succès', 'Erreur lors de la validation');
    }
  }

  void _rejectOwner(int ownerId, AdminProvider adminProvider) async {
    final notes = _rejectReasonController.text.trim();
    final success = await adminProvider.rejectOwner(ownerId, notes: notes.isNotEmpty ? notes : null);
    if (mounted) {
      _showResultSnackBar(success, 'Propriétaire rejeté avec succès', 'Erreur lors du rejet');
    }
  }

  void _showResultSnackBar(bool success, String successMessage, String errorMessage) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? successMessage : errorMessage),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  void _showRejectDialog(BuildContext context, String type, String name, int id, String entity) {
    _pendingRejectType = type;
    _pendingRejectName = name;
    _pendingRejectId = id;
    _pendingRejectEntity = entity;
    _rejectReasonController.clear();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Rejeter $type'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Êtes-vous sûr de vouloir rejeter $type "$name"?'),
            const SizedBox(height: 16),
            TextField(
              controller: _rejectReasonController,
              decoration: const InputDecoration(
                labelText: 'Motif du rejet (optionnel)',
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
            onPressed: () {
              Navigator.pop(context);
              _confirmReject();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }

  void _confirmReject() {
    final adminProvider = context.read<AdminProvider>();
    switch (_pendingRejectEntity) {
      case 'agent':
        _rejectAgent(_pendingRejectId, adminProvider);
        break;
      case 'owner':
        _rejectOwner(_pendingRejectId, adminProvider);
        break;
    }
  }

  @override
  void dispose() {
    _agentsScrollController.dispose();
    _ownersScrollController.dispose();
    _rejectReasonController.dispose();
    super.dispose();
  }
}

