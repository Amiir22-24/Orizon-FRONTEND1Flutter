// lib/features/owner/screens/owner_properties_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/owner_provider.dart';
import '../../../core/models/property.dart';
import '../../property/screens/create_property_screen.dart';
import '../../property_details/screens/property_details_screen.dart';

class OwnerPropertiesScreen extends StatefulWidget {
  const OwnerPropertiesScreen({super.key});

  @override
  State<OwnerPropertiesScreen> createState() => _OwnerPropertiesScreenState();
}

class _OwnerPropertiesScreenState extends State<OwnerPropertiesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentTabIndex = 0;

  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTabIndex = _tabController.index;
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OwnerProvider>().fetchOwnerProperties();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ownerProvider = context.watch<OwnerProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Propriétés'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _selectedStatus = value == 'all' ? null : value);
              context.read<OwnerProvider>().fetchOwnerProperties(
                status: value == 'all' ? null : value,
              );
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('Tous')),
              const PopupMenuItem(value: 'pending', child: Text('En Attente')),
              const PopupMenuItem(value: 'validated', child: Text('Validées')),
              const PopupMenuItem(value: 'rejected', child: Text('Rejetées')),
              const PopupMenuItem(value: 'draft', child: Text('Brouillon')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ownerProvider.fetchOwnerProperties(status: _selectedStatus);
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight + 60),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatChip(
                      icon: Icons.home_work,
                      label: 'Total',
                      value: ownerProvider.totalProperties.toString(),
                      color: Colors.white.withValues(alpha: 0.2 * 255),
                    ),
                    _buildStatChip(
                      icon: Icons.check_circle,
                      label: 'Disponibles',
                      value: ownerProvider.availableProperties.toString(),
                      color: Colors.green[100]!,
                      textColor: Colors.green[800]!,
                    ),
                    _buildStatChip(
                      icon: Icons.home,
                      label: 'Occupées',
                      value: ownerProvider.occupiedProperties.toString(),
                      color: Colors.orange[100]!,
                      textColor: Colors.orange[800]!,
                    ),
                  ],
                ),
              ),
              TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                tabs: const [
                  Tab(text: 'Disponibles', icon: Icon(Icons.check_circle_outline)),
                  Tab(text: 'Occupées', icon: Icon(Icons.home)),
                ],
              ),
            ],
          ),
        ),
      ),

      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPropertiesList(ownerProvider, showOccupied: false),
          _buildPropertiesList(ownerProvider, showOccupied: true),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    Color? textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor ?? Colors.white),
          const SizedBox(width: 4),
          Text(
            '$value ',
            style: TextStyle(
              color: textColor ?? Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: textColor ?? Colors.white,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertiesList(OwnerProvider ownerProvider, {required bool showOccupied}) {
    final properties = showOccupied
        ? ownerProvider.ownerProperties.where((p) => p.isOccupied).toList()
        : ownerProvider.ownerProperties.where((p) => !p.isOccupied).toList();

    final filteredProperties = _selectedStatus != null
        ? properties.where((p) => p.status == _selectedStatus).toList()
        : properties;

    if (ownerProvider.isLoading && ownerProvider.ownerProperties.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (filteredProperties.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              showOccupied ? Icons.home : Icons.home_work_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              showOccupied ? 'Aucune propriété occupée' : 'Aucune propriété disponible',
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ownerProvider.fetchOwnerProperties(status: _selectedStatus),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredProperties.length,
        itemBuilder: (context, index) {
          final property = filteredProperties[index];
          return OwnerPropertyCard(
            property: property,
            showOccupiedBadge: showOccupied,
            onEdit: () => _editProperty(property),
            onTap: () => _viewDetails(property),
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
      context.read<OwnerProvider>().fetchOwnerProperties(status: _selectedStatus);
    });
  }

  void _viewDetails(Property property) {
    if (property.isOccupied) {
      // Show bottom sheet with client and agent details
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => OccupiedPropertyDetailSheet(property: property),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PropertyDetailsScreen(property: property),
        ),
      );
    }
  }
}

class OwnerPropertyCard extends StatelessWidget {
  final Property property;
  final bool showOccupiedBadge;
  final VoidCallback onEdit;
  final VoidCallback onTap;

  const OwnerPropertyCard({
    super.key,
    required this.property,
    required this.showOccupiedBadge,
    required this.onEdit,
    required this.onTap,
  });

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'validated':
      case 'approved':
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
      case 'approved':
        return 'Validée';
      case 'pending':
        return 'En attente';
      case 'rejected':
        return 'Rejetée';
      case 'draft':
        return 'Brouillon';
      default:
        return status ?? 'Inconnu';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: CachedNetworkImage(
                    imageUrl: property.mainPhotoUrl,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 180,
                      color: Colors.grey[300],
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 180,
                      color: Colors.grey[300],
                      child: const Icon(Icons.home_work, size: 48, color: Colors.grey),
                    ),
                  ),
                ),
                if (property.isOccupied)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.home, size: 14, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'Occupée',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: _buildStarRating(property.starRating),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(property.status).withValues(alpha: 0.1 * 255),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: _getStatusColor(property.status)),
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
                  Text(
                    '${property.price.toStringAsFixed(0)} XOF',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 12),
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
                  if (property.isOccupied && property.occupiedByUserName != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.withValues(alpha: 0.3 * 255)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.person, size: 16, color: Colors.orange),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Occupé par: ${property.occupiedByUserName}',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.orange[800],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStarRating(int starRating) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.amber,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (index) {
          return Icon(
            index < starRating ? Icons.star : Icons.star_border,
            size: 14,
            color: Colors.white,
          );
        }),
      ),
    );
  }
}

/// Bottom sheet showing details of occupied property with client and agent info
class OccupiedPropertyDetailSheet extends StatelessWidget {
  final Property property;

  const OccupiedPropertyDetailSheet({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            // Property Image
            if (property.mainPhotoUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: property.mainPhotoUrl,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            
            // Property Info
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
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
                  Text(
                    '${property.price.toStringAsFixed(0)} XOF',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
            
            const Divider(),
            
            // Client Section
            _buildSectionHeader(
              icon: Icons.person,
              title: 'INFORMATIONS DU CLIENT',
              color: Colors.orange,
            ),
            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _buildInfoRow(
                    icon: Icons.person,
                    label: 'Nom',
                    value: property.occupiedByUserName ?? 'Non disponible',
                  ),
                  _buildInfoRow(
                    icon: Icons.calendar_today,
                    label: 'Date d\'occupation',
                    value: property.occupiedAt != null 
                        ? DateFormat('dd/MM/yyyy').format(property.occupiedAt!)
                        : 'Non disponible',
                  ),
                ],
              ),
            ),
            
            const Divider(),
            
            // Agent Section
            _buildSectionHeader(
              icon: Icons.person_outline,
              title: 'INFORMATIONS DE L\'AGENT',
              color: Colors.blue,
            ),
            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _buildInfoRow(
                    icon: Icons.badge,
                    label: 'Matricule Agent',
                    value: property.agentId != null ? 'AGT-${property.agentId}' : 'Non disponible',
                  ),
                  if (property.agentName != null)
                    _buildInfoRow(
                      icon: Icons.person,
                      label: 'Nom Agent',
                      value: property.agentName!,
                    ),
                  if (property.agentId == null)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Cette propriété a été créée directement par vous',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Action Buttons
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PropertyDetailsScreen(property: property),
                          ),
                        );
                      },
                      icon: const Icon(Icons.visibility),
                      label: const Text('Voir détails'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        // TODO: Navigate to chat with client
                      },
                      icon: const Icon(Icons.chat),
                      label: const Text('Contacter'),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1 * 255),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: Colors.grey[600]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

