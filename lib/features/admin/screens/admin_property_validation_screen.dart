import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/admin_provider.dart';
import '../../../core/models/property.dart';

class AdminPropertyValidationScreen extends StatefulWidget {
  const AdminPropertyValidationScreen({super.key});

  @override
  State<AdminPropertyValidationScreen> createState() => _AdminPropertyValidationScreenState();
}

class _AdminPropertyValidationScreenState extends State<AdminPropertyValidationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProperties();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadProperties() {
    final adminProvider = context.read<AdminProvider>();
    adminProvider.fetchPendingValidations();
    adminProvider.fetchNewProperties();
    adminProvider.fetchRejectedProperties();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Validation des Propriétés'),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'En Attente', icon: Icon(Icons.pending)),
            Tab(text: 'Nouvelles', icon: Icon(Icons.new_releases)),
            Tab(text: 'Rejetées', icon: Icon(Icons.cancel)),
          ],
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProperties,
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPendingValidationsTab(),
          _buildNewPropertiesTab(),
          _buildRejectedPropertiesTab(),
        ],
      ),
    );
  }

  Widget _buildPendingValidationsTab() {
    return Consumer<AdminProvider>(
      builder: (context, adminProvider, _) {
        if (adminProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final validations = adminProvider.pendingValidations;
        if (validations.isEmpty) {
          return _buildEmptyState('Aucune validation en attente');
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: validations.length,
          itemBuilder: (context, index) {
            final validation = validations[index];
            return _buildValidationCard(validation);
          },
        );
      },
    );
  }

  Widget _buildNewPropertiesTab() {
    return Consumer<AdminProvider>(
      builder: (context, adminProvider, _) {
        if (adminProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final properties = adminProvider.newProperties;
        if (properties.isEmpty) {
          return _buildEmptyState('Aucune nouvelle propriété');
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: properties.length,
          itemBuilder: (context, index) {
            final property = properties[index];
            return _buildPropertyCard(property, isNew: true);
          },
        );
      },
    );
  }

  Widget _buildRejectedPropertiesTab() {
    return Consumer<AdminProvider>(
      builder: (context, adminProvider, _) {
        if (adminProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final properties = adminProvider.rejectedProperties;
        if (properties.isEmpty) {
          return _buildEmptyState('Aucune propriété rejetée');
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: properties.length,
          itemBuilder: (context, index) {
            final property = properties[index];
            return _buildPropertyCard(property, isRejected: true);
          },
        );
      },
    );
  }

  Widget _buildValidationCard(Map<String, dynamic> validation) {
    final property = validation['property'];
    final user = validation['user'];

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1 * 255),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.pending, color: Colors.orange),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        property?['title'] ?? 'Propriété sans titre',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Par: ${user?['first_name']} ${user?['last_name']}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showRejectDialog(context, validation),
                    icon: const Icon(Icons.cancel, color: Colors.red),
                    label: const Text('Rejeter', style: TextStyle(color: Colors.red)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showValidateDialog(context, validation),
                    icon: const Icon(Icons.check),
                    label: const Text('Valider'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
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

  Widget _buildPropertyCard(Property property, {bool isNew = false, bool isRejected = false}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      child: InkWell(
        onTap: () => _showPropertyDetails(context, property),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                  image: property.mainPhotoUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(property.mainPhotoUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: property.mainPhotoUrl.isEmpty
                    ? const Icon(Icons.home, color: Colors.grey)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            property.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isNew
                                ? Colors.blue.withValues(alpha: 0.1 * 255)
                                : isRejected
                                    ? Colors.red.withValues(alpha: 0.1 * 255)
                                    : Colors.orange.withValues(alpha: 0.1 * 255),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isNew
                                ? 'Nouveau'
                                : isRejected
                                    ? 'Rejeté'
                                    : 'En attente',
                            style: TextStyle(
                              color: isNew
                                  ? Colors.blue
                                  : isRejected
                                      ? Colors.red
                                      : Colors.orange,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${property.city}, ${property.region}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${property.price.toStringAsFixed(0)} ${property.currency}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1E88E5),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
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
            message,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadProperties,
            icon: const Icon(Icons.refresh),
            label: const Text('Actualiser'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _showValidateDialog(BuildContext context, Map<String, dynamic> validation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Valider la propriété'),
        content: const Text('Êtes-vous sûr de vouloir valider cette propriété ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _validateProperty(validation);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Valider'),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(BuildContext context, Map<String, dynamic> validation) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rejeter la propriété'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Veuillez indiquer la raison du rejet :'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Raison du rejet',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _rejectProperty(validation, reasonController.text);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Rejeter'),
          ),
        ],
      ),
    );
  }

  void _showPropertyDetails(BuildContext context, Property property) {
    // TODO: Navigate to property details screen
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Détails de ${property.title}')),
    );
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rechercher'),
        content: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            labelText: 'Titre, ville, propriétaire...',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Future<void> _validateProperty(Map<String, dynamic> validation) async {
    try {
      final result = await context.read<AdminProvider>().validateProperty(
        validation['property']['id'],
        5, // Default 5 stars
      );

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Propriété validée avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        _loadProperties();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Erreur lors de la validation'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _rejectProperty(Map<String, dynamic> validation, String reason) async {
    try {
      final result = await context.read<AdminProvider>().rejectProperty(
        validation['property']['id'],
        reason,
      );

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Propriété rejetée'),
            backgroundColor: Colors.orange,
          ),
        );
        _loadProperties();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Erreur lors du rejet'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}