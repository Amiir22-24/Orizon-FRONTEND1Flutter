// lib/features/client/screens/client_available_properties_screen.dart
//
// Shows all UNOCCUPIED properties from all agents
// Features:
// - Search by city/title
// - Filter by amenities (structures)
// - Add to favorites
// - Chat with agent button

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/providers/property_provider.dart';
import '../../../core/providers/favorite_provider.dart';
import '../../../core/providers/chat_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/property.dart';
import '../../property_details/screens/property_details_screen.dart';
import '../../chat/screens/chat_detail_screen.dart';
import '../widgets/client_property_card.dart';
import 'client_owner_profile_screen.dart';

class ClientAvailablePropertiesScreen extends StatefulWidget {
  const ClientAvailablePropertiesScreen({super.key});

  @override
  State<ClientAvailablePropertiesScreen> createState() => _ClientAvailablePropertiesScreenState();
}

class _ClientAvailablePropertiesScreenState extends State<ClientAvailablePropertiesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<String> _selectedAmenities = [];
  String? _selectedPropertyType;
  
  // Available amenities for filtering
  final List<String> _amenities = [
    'WiFi',
    'Parking',
    'Climatisation',
    'Meublé',
    'Cuisine',
    'Machine à laver',
    'Télévision',
    'Piscine',
    'Jardin',
    'Sécurité',
    'Balcon',
    'Terrasse',
  ];
  
  final List<String> _propertyTypes = [
    'all',
    'apartment',
    'house',
    'studio',
    'villa',
    'room',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProperties();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProperties() async {
    final propertyProvider = context.read<PropertyProvider>();
    await propertyProvider.fetchProperties();
  }

  @override
  Widget build(BuildContext context) {
    final propertyProvider = context.watch<PropertyProvider>();
    final favoriteProvider = context.watch<FavoriteProvider>();
    
    // Filter only unoccupied properties
    final availableProperties = propertyProvider.properties.where((p) => !p.isOccupied).toList();
    
    // Apply search and filters
    final filteredProperties = _applyFilters(availableProperties);

    return Scaffold(
      body: Column(
        children: [
          // Search bar
          _buildSearchBar(),
          
          // Filter chips
          _buildFilterChips(),
          
          // Results count
          _buildResultsCount(filteredProperties.length),
          
          // Properties list
          Expanded(
            child: _buildPropertiesList(propertyProvider, filteredProperties, favoriteProvider),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showFilterBottomSheet,
        icon: const Icon(Icons.filter_list),
        label: const Text('Filtrer'),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() => _searchQuery = value);
        },
        decoration: InputDecoration(
          hintText: 'Rechercher une propriété...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[200],
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    if (_selectedAmenities.isEmpty && _selectedPropertyType == null) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          if (_selectedPropertyType != null && _selectedPropertyType != 'all')
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InputChip(
                label: Text(_getPropertyTypeLabel(_selectedPropertyType!)),
                selected: true,
                onDeleted: () => setState(() => _selectedPropertyType = null),
                selectedColor: const Color(0xFF1E88E5),
                labelStyle: const TextStyle(color: Colors.white),
              ),
            ),
          ..._selectedAmenities.map((amenity) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InputChip(
              label: Text(amenity),
              selected: true,
              onDeleted: () => setState(() => _selectedAmenities.remove(amenity)),
              selectedColor: Colors.green,
              labelStyle: const TextStyle(color: Colors.white),
            ),
          )),
          if (_selectedAmenities.isNotEmpty || _selectedPropertyType != null)
            TextButton(
              onPressed: () => setState(() {
                _selectedAmenities = [];
                _selectedPropertyType = null;
              }),
              child: const Text('Effacer'),
            ),
        ],
      ),
    );
  }

  Widget _buildResultsCount(int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.home, size: 16, color: Colors.grey),
          const SizedBox(width: 4),
          Text(
            '$count propriétés disponibles',
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertiesList(
    PropertyProvider propertyProvider,
    List<Property> properties,
    FavoriteProvider favoriteProvider,
  ) {
    if (propertyProvider.isLoading && propertyProvider.properties.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (properties.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'Aucune propriété trouvée',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _selectedAmenities = [];
                  _selectedPropertyType = null;
                  _searchQuery = '';
                });
              },
              icon: const Icon(Icons.clear_all),
              label: const Text('Effacer les filtres'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadProperties,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: properties.length,
        itemBuilder: (context, index) {
          final property = properties[index];
          final isFavorite = favoriteProvider.isFavorite(property.id);
          
          return ClientPropertyCard(
            property: property,
            isFavorite: isFavorite,
            onFavoriteToggle: () => _toggleFavorite(property, isFavorite),
            onChat: () => _startChatWithAgent(property),
            onViewOwner: () => _viewOwnerProfile(property),
            onTap: () => _viewProperty(property),
          );
        },
      ),
    );
  }

  List<Property> _applyFilters(List<Property> properties) {
    return properties.where((property) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesTitle = property.title.toLowerCase().contains(query);
        final matchesCity = property.city.toLowerCase().contains(query);
        final matchesRegion = property.region.toLowerCase().contains(query);
        if (!matchesTitle && !matchesCity && !matchesRegion) return false;
      }
      
      // Property type filter
      if (_selectedPropertyType != null && _selectedPropertyType != 'all') {
        if (property.propertyType != _selectedPropertyType) return false;
      }
      
      // Amenities filter
      if (_selectedAmenities.isNotEmpty) {
        if (!_selectedAmenities.every((amenity) => property.amenities.contains(amenity))) {
          return false;
        }
      }
      
      return true;
    }).toList();
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Filtres',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedAmenities = [];
                          _selectedPropertyType = null;
                        });
                        Navigator.pop(context);
                      },
                      child: const Text('Effacer tout'),
                    ),
                  ],
                ),
              ),
              
              const Divider(),
              
              // Property Type
              _buildFilterSectionTitle('Type de bien'),
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _propertyTypes.length,
                  itemBuilder: (context, index) {
                    final type = _propertyTypes[index];
                    final isSelected = _selectedPropertyType == type;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(_getPropertyTypeLabel(type)),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedPropertyType = selected ? type : null;
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Amenities
              _buildFilterSectionTitle('Commodités'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _amenities.map((amenity) {
                    final isSelected = _selectedAmenities.contains(amenity);
                    return FilterChip(
                      label: Text(amenity),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedAmenities.add(amenity);
                          } else {
                            _selectedAmenities.remove(amenity);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Apply button
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.check),
                    label: const Text('Appliquer les filtres'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E88E5),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  String _getPropertyTypeLabel(String type) {
    switch (type) {
      case 'apartment': return 'Appartement';
      case 'house': return 'Maison';
      case 'studio': return 'Studio';
      case 'villa': return 'Villa';
      case 'room': return 'Chambre';
      default: return 'Tous';
    }
  }

  Future<void> _toggleFavorite(Property property, bool isFavorite) async {
    final favoriteProvider = context.read<FavoriteProvider>();
    
    if (isFavorite) {
      favoriteProvider.removeFavorite(property.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${property.title} retiré des favoris'),
            action: SnackBarAction(
              label: 'Annuler',
              onPressed: () {
                favoriteProvider.addFavorite(property.id);
              },
            ),
          ),
        );
      }
    } else {
      favoriteProvider.addFavorite(property.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${property.title} ajouté aux favoris')),
        );
      }
    }
  }

  Future<void> _startChatWithAgent(Property property) async {
    final chatProvider = context.read<ChatProvider>();
    final authProvider = context.read<AuthProvider>();
    
    try {
      final conversation = await chatProvider.startConversation(
        propertyId: property.id,
        clientId: authProvider.user?.id,
        initialMessage: 'Bonjour, je suis intéressé(e) par cette propriété: ${property.title}',
      );
      
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatDetailScreen(conversation: conversation),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  void _viewProperty(Property property) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PropertyDetailsScreen(property: property),
      ),
    );
  }

  /// Navigate to owner profile screen
  void _viewOwnerProfile(Property property) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClientOwnerProfileScreen(property: property),
      ),
    );
  }
}

