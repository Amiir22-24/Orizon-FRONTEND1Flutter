// lib/features/admin/screens/admin_all_properties_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/admin_provider.dart';
import '../../../core/models/property.dart';
import '../../property/screens/create_property_screen.dart';

class AdminAllPropertiesScreen extends StatefulWidget {
  const AdminAllPropertiesScreen({super.key});

  @override
  State<AdminAllPropertiesScreen> createState() => _AdminAllPropertiesScreenState();
}

class _AdminAllPropertiesScreenState extends State<AdminAllPropertiesScreen> {
  String? _selectedStatus;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().fetchAllProperties();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Toutes les Propriétés'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _selectedStatus = value == 'all' ? null : value);
              context.read<AdminProvider>().fetchAllProperties(status: value == 'all' ? null : value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('Toutes')),
              const PopupMenuItem(value: 'pending', child: Text('En Attente')),
              const PopupMenuItem(value: 'validated', child: Text('Validées')),
              const PopupMenuItem(value: 'rejected', child: Text('Rejetées')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              adminProvider.fetchAllProperties(status: _selectedStatus);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Rechercher par titre, localité...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          // Error banner
          if (adminProvider.errorMessage != null && adminProvider.errorMessage!.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red[50],
                border: Border.all(color: Colors.red[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.error, color: Colors.red[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      adminProvider.errorMessage!,
                      style: TextStyle(color: Colors.red[700], fontSize: 14),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.red[700], size: 18),
                    onPressed: () => adminProvider.clearError(),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _buildPropertiesList(adminProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertiesList(AdminProvider adminProvider) {
    if (adminProvider.isPropertiesLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Filtrer les propriétés selon la recherche
    final filteredProperties = adminProvider.allProperties.where((property) {
      if (_searchQuery.isEmpty) return true;
      
      final matchesTitle = property.title.toLowerCase().contains(_searchQuery);
      final matchesCity = property.city.toLowerCase().contains(_searchQuery);
      final matchesRegion = property.region.toLowerCase().contains(_searchQuery);
      
      return matchesTitle || matchesCity || matchesRegion;
    }).toList();

    if (filteredProperties.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.home_work_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucune propriété trouvée',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => adminProvider.fetchAllProperties(status: _selectedStatus),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredProperties.length,
        itemBuilder: (context, index) {
          final property = filteredProperties[index];
          return AdminPropertyCard(
            property: property,
            onEdit: () => _editProperty(property),
            onDelete: () => _confirmDelete(property),
            onValidate: property.status == 'pending' 
                ? () => _validateProperty(property) 
                : null,
          );
        },
      ),
    );
  }

  void _editProperty(Property property) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreatePropertyScreen(property: property),
      ),
    ).then((_) {
      context.read<AdminProvider>().fetchAllProperties(status: _selectedStatus);
    });
  }

  void _confirmDelete(Property property) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer "${property.title}" ?\n\nCette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteProperty(property.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _deleteProperty(int propertyId) async {
    final adminProvider = context.read<AdminProvider>();
    final success = await adminProvider.deleteProperty(propertyId);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Propriété supprimée avec succès')),
      );
      adminProvider.fetchAllProperties(status: _selectedStatus);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            adminProvider.errorMessage ?? 'Erreur lors de la suppression',
          ),
        ),
      );
    }
  }

  void _validateProperty(Property property) {
    int selectedStars = property.starRating > 0 ? property.starRating : 5;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Valider la Propriété'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Attribuer un nombre d\'étoiles :'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  onPressed: () {
                    setState(() => selectedStars = index + 1);
                  },
                  icon: Icon(
                    index < selectedStars ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 32,
                  ),
                );
              }),
            ),
            Text('$selectedStars étoile${selectedStars > 1 ? 's' : ''}'),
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
              _doValidateProperty(property.id, selectedStars);
            },
            child: const Text('Valider'),
          ),
        ],
      ),
    );
  }

  void _doValidateProperty(int propertyId, int stars) async {
    final adminProvider = context.read<AdminProvider>();
    final result = await adminProvider.validateProperty(propertyId, stars);
    final success = result['success'] == true;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Propriété validée avec succès')),
      );
      adminProvider.fetchAllProperties(status: _selectedStatus);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur lors de la validation')),
      );
    }
  }
}

class AdminPropertyCard extends StatelessWidget {
  final Property property;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onValidate;

  const AdminPropertyCard({
    super.key,
    required this.property,
    required this.onEdit,
    required this.onDelete,
    this.onValidate,
  });

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'validated':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String? status) {
    switch (status) {
      case 'validated':
        return 'Validée';
      case 'pending':
        return 'En attente';
      case 'rejected':
        return 'Rejetée';
      default:
        return status ?? 'Inconnu';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Container(
            height: 160,
            width: double.infinity,
            color: Colors.grey[200],
            child: property.mainPhotoUrl.isNotEmpty
                ? Image.network(
                    property.mainPhotoUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.home_work,
                      size: 48,
                      color: Colors.grey,
                    ),
                  )
                : const Icon(
                    Icons.home_work,
                    size: 48,
                    color: Colors.grey,
                  ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and status
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        property.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(property.status).withValues(alpha: 0.1 * 255),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: _getStatusColor(property.status),
                        ),
                      ),
                      child: Text(
                        _getStatusText(property.status),
                        style: TextStyle(
                          color: _getStatusColor(property.status),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Location
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '${property.city}, ${property.region}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Price
                Text(
                  '${property.price.toStringAsFixed(0)} FCFA',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),

                // Agent/Owner info
                if (property.ownerName != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.person, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        property.ownerName!,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 12),

                // Features
                Row(
                  children: [
                    if (property.bedrooms != null)
                      Row(
                        children: [
                          const Icon(Icons.bed, size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text('${property.bedrooms} ch.', style: const TextStyle(color: Colors.grey)),
                          const SizedBox(width: 12),
                        ],
                      ),
                    if (property.bathrooms != null)
                      Row(
                        children: [
                          const Icon(Icons.bathtub, size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text('${property.bathrooms} sdb', style: const TextStyle(color: Colors.grey)),
                          const SizedBox(width: 12),
                        ],
                      ),
                    if (property.surfaceArea != null)
                      Row(
                        children: [
                          const Icon(Icons.square_foot, size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text('${property.surfaceArea} m²', style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                // Action buttons
                Row(
                  children: [
                    if (onValidate != null)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: onValidate,
                          icon: const Icon(Icons.check, size: 18),
                          label: const Text('Valider'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    if (onValidate != null) const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text('Modifier'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.blue,
                          side: const BorderSide(color: Colors.blue),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete, size: 18),
                        label: const Text('Supprimer'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

