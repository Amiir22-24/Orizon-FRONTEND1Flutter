import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/admin_provider.dart';

class AdminAgentsScreen extends StatefulWidget {
  const AdminAgentsScreen({super.key});

  @override
  State<AdminAgentsScreen> createState() => _AdminAgentsScreenState();
}

class _AdminAgentsScreenState extends State<AdminAgentsScreen> {
  final TextEditingController _rejectReasonController = TextEditingController();
  final TextEditingController _createEmailController = TextEditingController();
  final TextEditingController _createFirstNameController = TextEditingController();
  final TextEditingController _createLastNameController = TextEditingController();
  final TextEditingController _createPhoneController = TextEditingController();
  final TextEditingController _createPasswordController = TextEditingController();
  final TextEditingController _createCommissionController = TextEditingController();
  int _pendingRejectId = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().fetchPendingAgents();
    });
  }

  Future<void> _showCreateAgentDialog() async {
    _createEmailController.clear();
    _createFirstNameController.clear();
    _createLastNameController.clear();
    _createPhoneController.clear();
    _createPasswordController.clear();
    _createCommissionController.text = '10.0';

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Créer Nouvel Agent'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _createFirstNameController,
                decoration: const InputDecoration(labelText: 'Prénom'),
              ),
              TextFormField(
                controller: _createLastNameController,
                decoration: const InputDecoration(labelText: 'Nom'),
              ),
              TextFormField(
                controller: _createEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextFormField(
                controller: _createPhoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Téléphone'),
              ),
              TextFormField(
                controller: _createPasswordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Mot de passe (min 8)'),
              ),
              TextFormField(
                controller: _createCommissionController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Commission % (défaut 10)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: _createAgent,
            child: const Text('Créer Agent'),
          ),
        ],
      ),
    );
  }

  Future<void> _createAgent() async {
    final adminProvider = context.read<AdminProvider>();
    Navigator.pop(context); // Close dialog

    final data = {
      'first_name': _createFirstNameController.text.trim(),
      'last_name': _createLastNameController.text.trim(),
      'email': _createEmailController.text.trim(),
      'phone': _createPhoneController.text.trim(),
      'password': _createPasswordController.text,
      'commission_rate': double.tryParse(_createCommissionController.text) ?? 10.0,
    };

    final success = await adminProvider.createAgent(data);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agent créé! Matricule envoyé par email.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion Agents'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AdminProvider>(
        builder: (context, adminProvider, _) {
          // Error banner
          if (adminProvider.errorMessage != null && adminProvider.errorMessage!.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(adminProvider.errorMessage!),
                  backgroundColor: Colors.red,
                  action: SnackBarAction(
                    label: 'Fermer',
                    onPressed: () => adminProvider.clearError(),
                  ),
                ),
              );
            });
          }

          if (adminProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (adminProvider.pendingAgents.isEmpty) {
            return const Center(
              child: Text('Aucun agent en attente de validation'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: adminProvider.pendingAgents.length,
            itemBuilder: (context, index) {
              final agent = adminProvider.pendingAgents[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar et informations de base
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundImage: agent.avatar != null
                                ? NetworkImage(agent.avatar!)
                                : null,
                            child: agent.avatar == null
                                ? Text(agent.firstName?[0] ?? 'A')
                                : null,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${agent.firstName ?? ''} ${agent.lastName ?? ''}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  agent.email,
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                Text(
                                  agent.phone ?? 'Téléphone non fourni',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Informations sur le profil agent (si disponible)
                      if (agent.agentProfile != null) ...[
                        const Text(
                          'Informations Agent:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Numéro d\'immatriculation: ${agent.agentProfile!.registrationNumber}',
                          style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        Text('Commission: ${agent.agentProfile!.commissionRate}%'),
                        if (agent.agentProfile!.territories.isNotEmpty)
                          Text('Territoires: ${agent.agentProfile!.territories.join(', ')}'),
                        const SizedBox(height: 8),
                      ],

                      // Bouton pour voir les documents
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => _showDocuments(agent),
                          child: const Text('Voir les Documents'),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Boutons d'action
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _validateAgent(agent.id),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Valider'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _rejectAgent(agent.id),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.red),
                                foregroundColor: Colors.red,
                              ),
                              child: const Text('Rejeter'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _validateAgent(int agentId) async {
    final adminProvider = context.read<AdminProvider>();
    final success = await adminProvider.validateAgent(agentId);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Agent validé avec succès'),
          backgroundColor: Colors.green,
        ),
      );
      // Refresh the list
      adminProvider.fetchPendingAgents();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur lors de la validation')),
      );
    }
  }

  void _rejectAgent(int agentId) {
    _pendingRejectId = agentId;
    _rejectReasonController.clear();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rejeter l\'agent'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Êtes-vous sûr de vouloir rejeter cet agent?'),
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
              _confirmRejectAgent();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Confirmer le rejet'),
          ),
        ],
      ),
    );
  }

  void _confirmRejectAgent() async {
    final notes = _rejectReasonController.text.trim();
    final adminProvider = context.read<AdminProvider>();
    final success = await adminProvider.rejectAgent(_pendingRejectId, notes: notes.isNotEmpty ? notes : null);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Agent rejeté avec succès'),
          backgroundColor: Colors.green,
        ),
      );
      adminProvider.fetchPendingAgents();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur lors du rejet')),
      );
    }
  }

  void _showDocuments(dynamic agent) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Documents de l\'Agent'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${agent.firstName ?? ''} ${agent.lastName ?? ''}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text('Documents à vérifier:'),
              const SizedBox(height: 8),
              const Text('• Carte d\'identité'),
              const Text('• Justificatif de domicile'),
              const Text('• Attestation d\'immatriculation'),
              const Text('• RIB'),
              const SizedBox(height: 16),
              const Text(
                'Note: Le numéro d\'immatriculation sera généré automatiquement lors de la validation.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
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

  @override
  void dispose() {
    _rejectReasonController.dispose();
    super.dispose();
  }
}
