// lib/features/admin/screens/admin_owners_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/admin_provider.dart';

class AdminOwnersScreen extends StatefulWidget {
  const AdminOwnersScreen({super.key});

  @override
  State<AdminOwnersScreen> createState() => _AdminOwnersScreenState();
}

class _AdminOwnersScreenState extends State<AdminOwnersScreen> {
  final TextEditingController _rejectReasonController = TextEditingController();
  int _pendingRejectId = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().fetchPendingOwners();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Propriétaires en Attente'),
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

          if (adminProvider.pendingOwners.isEmpty) {
            return const Center(
              child: Text('Aucun propriétaire en attente de validation'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: adminProvider.pendingOwners.length,
            itemBuilder: (context, index) {
              final owner = adminProvider.pendingOwners[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.purple,
                            child: Text(
                              owner.firstName?[0] ?? 'P',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${owner.firstName ?? ''} ${owner.lastName ?? ''}'.trim(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  owner.email,
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                Text(
                                  owner.phone ?? '',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                // TODO: Afficher le type de propriétaire quand disponible
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // TODO: Afficher les documents quand ils seront disponibles dans le modèle
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _validateOwner(owner.id),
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
                              onPressed: () => _rejectOwner(owner.id),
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

  void _validateOwner(int ownerId) async {
    final adminProvider = context.read<AdminProvider>();
    final success = await adminProvider.validateOwner(ownerId);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Propriétaire validé avec succès')),
      );
      // Refresh the list
      adminProvider.fetchPendingOwners();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur lors de la validation')),
      );
    }
  }

  void _rejectOwner(int ownerId) {
    _pendingRejectId = ownerId;
    _rejectReasonController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rejeter le propriétaire'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Êtes-vous sûr de vouloir rejeter ce propriétaire?'),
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
              _confirmRejectOwner();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Confirmer le rejet'),
          ),
        ],
      ),
    );
  }

  void _confirmRejectOwner() async {
    final notes = _rejectReasonController.text.trim();
    final adminProvider = context.read<AdminProvider>();
    final success = await adminProvider.rejectOwner(_pendingRejectId, notes: notes.isNotEmpty ? notes : null);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Propriétaire rejeté avec succès'),
          backgroundColor: Colors.green,
        ),
      );
      adminProvider.fetchPendingOwners();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur lors du rejet')),
      );
    }
  }

  @override
  void dispose() {
    _rejectReasonController.dispose();
    super.dispose();
  }
}
