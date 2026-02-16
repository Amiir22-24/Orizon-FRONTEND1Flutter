// lib/features/client/screens/client_properties_filter_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/property_provider.dart';
import '../../../core/models/property.dart';
import '../../property_details/screens/property_details_screen.dart';

class ClientPropertiesFilterScreen extends StatefulWidget {
  const ClientPropertiesFilterScreen({super.key});

  @override
  State<ClientPropertiesFilterScreen> createState() => _ClientPropertiesFilterScreenState();
}

class _ClientPropertiesFilterScreenState extends State<ClientPropertiesFilterScreen> {
  String? _selectedPropertyType;
  RangeValues _priceRange = const RangeValues(0, 500000);
  List<String> _selectedAmenities = [];
  int _minStarRating = 0;
  String _searchLocation = '';
  
  final List<String> _propertyTypes = [
    'all', 'apartment', 'house', 'studio', 'villa', 'room',
  ];
  
  final List<String> _amenities = [
    'WiFi', 'Parking', 'Climatisation', 'Meublé', 'Cuisine',
    'Machine à laver', 'Télévision', 'Piscine', 'Jardin',
    'Sécurité', 'Balcon', 'Terrasse',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PropertyProvider>().clearFilters();
    });
  }

  @override
  Widget build(BuildContext context) {
    final propertyProvider = context.watch<PropertyProvider>();
    final filteredProperties = _filterProperties(propertyProvider.properties);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Propriétés Disponibles'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterBottomSheet,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<PropertyProvider>().clearFilters(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildLocationSearch(),
          if (_hasActiveFilters) _buildActiveFiltersChips(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.home, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text('${filteredProperties.length} propriétés', style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          Expanded(
            child: _buildPropertiesGrid(propertyProvider, filteredProperties),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showFilterBottomSheet,
        icon: const Icon(Icons.filter_list),
        label: const Text('Filtrer'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildLocationSearch() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: TextField(
        onChanged: (value) {
          setState(() => _searchLocation = value);
          if (value.length >= 3) {
            context.read<PropertyProvider>().setFilters(city: value);
          } else if (value.isEmpty) {
            context.read<PropertyProvider>().clearFilters();
          }
        },
        decoration: InputDecoration(
          hintText: 'Rechercher par ville ou région...',
          prefixIcon: const Icon(Icons.location_on),
          suffixIcon: _searchLocation.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    setState(() => _searchLocation = '');
                    context.read<PropertyProvider>().clearFilters();
                  },
                )
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.grey[100],
        ),
      ),
    );
  }

  Widget _buildActiveFiltersChips() {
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
                selectedColor: Theme.of(context).primaryColor,
                labelStyle: const TextStyle(color: Colors.white),
              ),
            ),
          if (_priceRange.start > 0 || _priceRange.end < 500000)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InputChip(
                label: Text('${_priceRange.start.toInt()}-${_priceRange.end.toInt()} XOF'),
                selected: true,
                onDeleted: () => setState(() => _priceRange = const RangeValues(0, 500000)),
                selectedColor: Theme.of(context).primaryColor,
                labelStyle: const TextStyle(color: Colors.white),
              ),
            ),
          if (_minStarRating > 0)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InputChip(
                label: Row(mainAxisSize: MainAxisSize.min, children: List.generate(5, (index) {
                  return Icon(index < _minStarRating ? Icons.star : Icons.star_border, size: 14, color: Colors.white);
                })),
                selected: true,
                onDeleted: () => setState(() => _minStarRating = 0),
                selectedColor: Colors.amber,
                labelStyle: const TextStyle(color: Colors.white),
              ),
            ),
          if (_selectedAmenities.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InputChip(
                label: Text('${_selectedAmenities.length} commodités'),
                selected: true,
                onDeleted: () => setState(() => _selectedAmenities = []),
                selectedColor: Colors.green,
                labelStyle: const TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPropertiesGrid(PropertyProvider propertyProvider, List<Property> properties) {
    if (propertyProvider.isLoading && propertyProvider.properties.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (properties.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Aucune propriété trouvée', style: TextStyle(fontSize: 18, color: Colors.grey)),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _clearFilters,
              icon: const Icon(Icons.clear_all),
              label: const Text('Effacer les filtres'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => context.read<PropertyProvider>().clearFilters(),
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, childAspectRatio: 0.75, crossAxisSpacing: 12, mainAxisSpacing: 12,
        ),
        itemCount: properties.length,
        itemBuilder: (context, index) => FilterPropertyCard(
          property: properties[index],
          onTap: () => _viewProperty(properties[index]),
        ),
      ),
    );
  }

  List<Property> _filterProperties(List<Property> properties) {
    return properties.where((property) {
      if (_selectedPropertyType != null && _selectedPropertyType != 'all' && property.propertyType != _selectedPropertyType) return false;
      if (property.price < _priceRange.start || property.price > _priceRange.end) return false;
      if (property.starRating < _minStarRating) return false;
      if (_selectedAmenities.isNotEmpty) {
        final propertyAmenities = property.amenities;
        if (!_selectedAmenities.every((amenity) => propertyAmenities.contains(amenity))) return false;
      }
      return true;
    }).toList();
  }

  bool get _hasActiveFilters =>
      _selectedPropertyType != null || _priceRange.start > 0 || _priceRange.end < 500000 || _minStarRating > 0 || _selectedAmenities.isNotEmpty;

  void _clearFilters() {
    setState(() {
      _selectedPropertyType = null;
      _priceRange = const RangeValues(0, 500000);
      _selectedAmenities = [];
      _minStarRating = 0;
      _searchLocation = '';
    });
    context.read<PropertyProvider>().clearFilters();
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(margin: const EdgeInsets.symmetric(vertical: 12), width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            Padding(padding: const EdgeInsets.all(16), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Filtres', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              TextButton(onPressed: _clearFilters, child: const Text('Effacer tout')),
            ])),
            const Divider(),
            _buildSectionTitle('Type de bien'),
            SizedBox(height: 40, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: _propertyTypes.length, itemBuilder: (context, index) {
              final type = _propertyTypes[index];
              final isSelected = _selectedPropertyType == type;
              return Padding(padding: const EdgeInsets.only(right: 8), child: FilterChip(
                label: Text(_getPropertyTypeLabel(type)),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() => _selectedPropertyType = selected ? type : null);
                  context.read<PropertyProvider>().setFilters(propertyType: selected ? type : null);
                },
              ));
            })),
            const SizedBox(height: 16),
            _buildSectionTitle('Fourchette de prix (XOF)'),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(children: [
              Text('${_priceRange.start.toInt()}'),
              const SizedBox(width: 16),
              Expanded(child: RangeSlider(values: _priceRange, min: 0, max: 500000, divisions: 10, onChanged: (values) => setState(() => _priceRange = values))),
              const SizedBox(width: 16),
              Text('${_priceRange.end.toInt()}'),
            ])),
            const SizedBox(height: 16),
            _buildSectionTitle('Note minimale'),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(
              children: List.generate(5, (index) {
                final star = index + 1;
                return IconButton(icon: Icon(star <= _minStarRating ? Icons.star : Icons.star_border, color: Colors.amber, size: 32), onPressed: () {
                  setState(() => _minStarRating = star == _minStarRating ? star - 1 : star);
                  context.read<PropertyProvider>().setFilters(starRating: _minStarRating > 0 ? _minStarRating : null);
                });
              }),
            )),
            const SizedBox(height: 16),
            _buildSectionTitle('Commodités'),
            Wrap(spacing: 8, runSpacing: 8, children: _amenities.map((amenity) {
              final isSelected = _selectedAmenities.contains(amenity);
              return FilterChip(label: Text(amenity), selected: isSelected, onSelected: (selected) {
                setState(() => selected ? _selectedAmenities.add(amenity) : _selectedAmenities.remove(amenity));
              });
            }).toList()),
            const SizedBox(height: 24),
            Padding(padding: const EdgeInsets.all(16), child: SizedBox(width: double.infinity, child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.check),
              label: const Text('Appliquer les filtres'),
              style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, foregroundColor: Colors.white),
            ))),
          ]),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) => Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)));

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

  void _viewProperty(Property property) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => PropertyDetailsScreen(property: property)));
  }
}

class FilterPropertyCard extends StatelessWidget {
  final Property property;
  final VoidCallback onTap;
  const FilterPropertyCard({super.key, required this.property, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(onTap: onTap, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(flex: 3, child: Stack(children: [
          Container(width: double.infinity, color: Colors.grey[300], child: property.mainPhotoUrl.isNotEmpty
              ? Image.network(property.mainPhotoUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.home_work, size: 48, color: Colors.grey))
              : const Icon(Icons.home_work, size: 48, color: Colors.grey)),
          Positioned(top: 8, left: 8, child: _buildStarRating()),
        ])),
        Expanded(flex: 2, child: Padding(padding: const EdgeInsets.all(8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(property.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
          Row(children: [const Icon(Icons.location_on, size: 12, color: Colors.grey), Expanded(child: Text('${property.city}', style: const TextStyle(fontSize: 11, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis))]),
          Text('${property.price.toStringAsFixed(0)} XOF', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.green)),
        ]))),
      ])),
    );
  }

  Widget _buildStarRating() {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: List.generate(5, (index) => Icon(index < property.starRating ? Icons.star : Icons.star_border, size: 10, color: Colors.white))),
    );
  }
}
