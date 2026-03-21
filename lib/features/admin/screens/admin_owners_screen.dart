// lib/features/admin/screens/admin_owners_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/admin_provider.dart';
import '../../../core/services/api_service.dart';

class AdminOwnersScreen extends StatefulWidget {
  const AdminOwnersScreen({super.key});

  @override
  State<AdminOwnersScreen> createState() => _AdminOwnersScreenState();
}

class _AdminOwnersScreenState extends State<AdminOwnersScreen> {
  final TextEditingController _rejectReasonController = TextEditingController();
  int _pendingRejectId = 0;

  final TextEditingController _createFirstNameController = TextEditingController();
  final TextEditingController _createLastNameController = TextEditingController();
  final TextEditingController _createEmailController = TextEditingController();
  final TextEditingController _createPhoneController = TextEditingController();
  final TextEditingController _createPasswordController = TextEditingController();
  final TextEditingController _createOwnerTypeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().fetchPendingOwners();
    });
  }

  Future<void> _showCreateOwnerDialog() async {
    _createFirstNameController.clear();
    _createLastNameController.clear();
    _createEmailController.clear();
    _createPhoneController.clear();
    _createPasswordController.clear();
    _createOwnerTypeController.text = 'individual';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Créer Nouveau Propriétaire'),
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
                controller: _createOwnerTypeController,
                decoration: const InputDecoration(labelText: 'Type (individual/company)'),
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
            onPressed: _createOwner,
            child: const Text('Créer Propriétaire'),
          ),
        ],
      ),
    );
  }

  Future<void> _createOwner() async {
    Navigator.pop(context);

    final data = {
      'first_name': _createFirstNameController.text.trim(),
      'last_name': _createLastNameController.text.trim(),
      'email': _createEmailController.text.trim(),
      'phone': _createPhoneController.text.trim(),
      'password': _createPasswordController.text,
      'owner_type': _createOwnerTypeController.text.trim(),
    };

    try {
      final response = await ApiService.post('/admin/owners', data: data);
      final responseData = response.data;
      if (responseData['success'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Propriétaire créé! Matricule envoyé par email.')),
        );
        context.read<AdminProvider>().fetchPendingOwners();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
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
          final fab = FloatingActionButton.extended(
            onPressed: _showCreateOwnerDialog,
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.person_add),
            label: const Text('Créer Propriétaire'),
            tooltip: 'Ajouter un nouveau propriétaire',
          );

          if (adminProvider.isLoading) {
            return Scaffold(
              body: Center(child: CircularProgressIndicator()),
              floatingActionButton: fab,
            );
          }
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
