// lib/features/property/screens/create_property_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/agent_provider.dart';
import '../../../core/providers/owner_provider.dart';
import '../../../core/models/property.dart';
import '../../property_details/screens/property_details_screen.dart';
import '../../property/widgets/google_maps_picker.dart';

class CreatePropertyScreen extends StatefulWidget {
  final Property? property; // If editing existing property

  const CreatePropertyScreen({super.key, this.property});

  @override
  State<CreatePropertyScreen> createState() => _CreatePropertyScreenState();
}

class _CreatePropertyScreenState extends State<CreatePropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _regionController = TextEditingController();
  final _neighborhoodController = TextEditingController();
  final _bedroomsController = TextEditingController();
  final _bathroomsController = TextEditingController();
  final _surfaceAreaController = TextEditingController();
  final _floorsController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final _ownerMatriculeController = TextEditingController();

  String? _selectedCatalogType;
  String? _selectedPropertyType;
  String? _selectedOperationType;
  String? _selectedPricePeriod;
  String? _selectedCondition;
  bool _isLoading = false;

  // Photos
  final List<XFile> _selectedPhotos = [];
  final ImagePicker _picker = ImagePicker();

  // Amenities
  final List<String> _availableAmenities = [
    'garage', 'cuisine_equipee', 'balcon', 'climatisation', 'piscine',
    'jardin', 'security', 'elevator', 'furnished', 'internet',
    'water_included', 'electricity_included', 'parking', 'guard', 'terrasse'
  ];
  final Set<String> _selectedAmenities = {};

  final List<String> _catalogTypes = ['residential', 'commercial', 'project'];
  final Map<String, List<String>> _propertyTypesByCatalog = {
    'residential': ['appartement', 'maison', 'villa', 'studio', 'duplex', 'loft'],
    'commercial': ['bureau', 'boutique', 'entrepôt', 'local_commercial', 'immeuble'],
    'project': ['terrain', 'terrain_constructible', 'terrain_agricole'],
  };
  final List<String> _operationTypes = ['rent', 'sale', 'lease', 'reservation'];
  final List<String> _pricePeriods = ['monthly', 'daily', 'annual'];
  final List<String> _conditions = ['new', 'good', 'average', 'to_renovate'];

  @override
  void initState() {
    super.initState();
    if (widget.property != null) {
      _loadPropertyData();
    } else {
      // Default values
      _selectedCatalogType = 'residential';
      _selectedOperationType = 'sale';
      _selectedPricePeriod = 'monthly';
      _selectedCondition = 'good';
      _cityController.text = 'Lomé';
      _regionController.text = 'Maritime';
    }
  }

  void _loadPropertyData() {
    final property = widget.property!;
    _titleController.text = property.title;
    _descriptionController.text = property.description;
    _priceController.text = property.price.toString();
    _addressController.text = property.address;
    _cityController.text = property.city;
    _regionController.text = property.region;
    _neighborhoodController.text = property.neighborhood ?? '';
    _ownerMatriculeController.text = property.ownerMatricule ?? '';
    _bedroomsController.text = property.bedrooms?.toString() ?? '';
    _bathroomsController.text = property.bathrooms?.toString() ?? '';
    _surfaceAreaController.text = property.surfaceArea?.toString() ?? '';
    _floorsController.text = property.floors?.toString() ?? '';
    _latitudeController.text = property.latitude.toString();
    _longitudeController.text = property.longitude.toString();

    _selectedCatalogType = property.catalogType;
    _selectedPropertyType = property.propertyType;
    _selectedOperationType = property.operationType;
    _selectedPricePeriod = property.pricePeriod;
    // Convertir les anciennes valeurs de condition si nécessaire
    String condition = property.condition;
    if (condition == 'renovation_needed') {
      condition = 'to_renovate';
    }
    _selectedCondition = condition;
    _selectedAmenities.clear();
    _selectedAmenities.addAll(Set.from(property.amenities));
    // For photos, since they are stored as paths and not XFile objects, we initialize as empty for editing
    _selectedPhotos.clear();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _regionController.dispose();
    _neighborhoodController.dispose();
    _bedroomsController.dispose();
    _bathroomsController.dispose();
    _surfaceAreaController.dispose();
    _floorsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.property == null ? 'Ajouter une Propriété' : 'Modifier la Propriété'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type de catalogue
              const Text('Type de Catalogue', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCatalogType,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                items: _catalogTypes.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedCatalogType = value),
                validator: (value) => value == null ? 'Champ requis' : null,
              ),

              const SizedBox(height: 16),

              // Type de propriété
              const Text('Type de Propriété', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedPropertyType,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                items: (_propertyTypesByCatalog[_selectedCatalogType] ?? []).map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.replaceAll('_', ' ').capitalize()),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedPropertyType = value),
                validator: (value) => value == null ? 'Champ requis' : null,
              ),

              const SizedBox(height: 16),

              // Type d'opération
              const Text('Type d\'Opération', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedOperationType,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                items: _operationTypes.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.capitalize()),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedOperationType = value),
                validator: (value) => value == null ? 'Champ requis' : null,
              ),

              const SizedBox(height: 16),

              // Titre
              const Text('Titre', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Titre de l\'annonce',
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),

              const SizedBox(height: 16),

              // Description
              const Text('Description', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Description détaillée',
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),

              const SizedBox(height: 16),

              // Prix
              const Text('Prix', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Prix en FCFA',
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),

              const SizedBox(height: 16),

              // Période de prix
              const Text('Période de Prix', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedPricePeriod,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                items: _pricePeriods.map((period) {
                  return DropdownMenuItem(
                    value: period,
                    child: Text(period.capitalize()),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedPricePeriod = value),
              ),

              const SizedBox(height: 16),

              // État
              const Text('État', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCondition,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                items: _conditions.map((condition) {
                  return DropdownMenuItem(
                    value: condition,
                    child: Text(condition.capitalize()),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedCondition = value),
              ),

              const SizedBox(height: 16),

              // Adresse
              const Text('Adresse', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Adresse complète',
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),

              const SizedBox(height: 16),

              // Ville
              const Text('Ville', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Ville',
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),

              const SizedBox(height: 16),

              // Région
              const Text('Région', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _regionController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Région',
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),

              const SizedBox(height: 16),

              // Quartier
              const Text('Quartier', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _neighborhoodController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Quartier',
                ),
              ),

              const SizedBox(height: 16),

              // Matricule du propriétaire
              const Text('Matricule du Propriétaire', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _ownerMatriculeController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Entrez le matricule du propriétaire',
                  prefixIcon: Icon(Icons.badge),
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),

              const SizedBox(height: 16),

              // Caractéristiques
              const Text('Caractéristiques', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _bedroomsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Chambres',
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _bathroomsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Salles de bain',
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _surfaceAreaController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Surface (m²)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _floorsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Étages',
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Position GPS
              const Text('Position GPS', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              
              // Afficher les coordonnées actuelles si disponibles
              if (_latitudeController.text.isNotEmpty && _longitudeController.text.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    border: Border.all(color: Colors.green[200]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green[700], size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Position définie',
                              style: TextStyle(
                                color: Colors.green[800],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${_latitudeController.text}, ${_longitudeController.text}',
                              style: TextStyle(
                                color: Colors.green[700],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.clear, color: Colors.green[700]),
                        onPressed: () {
                          setState(() {
                            _latitudeController.clear();
                            _longitudeController.clear();
                          });
                        },
                      ),
                    ],
                  ),
                ),
              
              const SizedBox(height: 12),
              
              // Bouton pour ouvrir le sélecteur de carte
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _showMapsPicker,
                  icon: const Icon(Icons.map, size: 20),
                  label: const Text('Sélectionner la position sur la carte'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              
              const SizedBox(height: 8),
              
              // Coordonnées GPS manuelles (optionnel)
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _latitudeController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Latitude',
                        hintText: '6.1725',
                        prefixIcon: Icon(Icons.place),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _longitudeController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Longitude',
                        hintText: '1.2314',
                        prefixIcon: Icon(Icons.location_on),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Équipements
              const Text('Équipements', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableAmenities.map((amenity) {
                  return FilterChip(
                    label: Text(amenity.replaceAll('_', ' ').capitalize()),
                    selected: _selectedAmenities.contains(amenity),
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

              const SizedBox(height: 16),

              // Photos
              const Text('Photos', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickImages,
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Sélectionner des photos'),
                  ),
                  const SizedBox(width: 16),
                  Text('${_selectedPhotos.length} photo(s) sélectionnée(s)'),
                ],
              ),
              if (_selectedPhotos.isNotEmpty) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _selectedPhotos.length,
                    itemBuilder: (context, index) {
                      return Container(
                        width: 100,
                        margin: const EdgeInsets.only(right: 8),
                        child: Stack(
                          children: [
                            _buildSafeImage(_selectedPhotos[index].path, 100, 100),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: IconButton(
                                icon: const Icon(Icons.close, color: Colors.red),
                                onPressed: () {
                                  setState(() {
                                    _selectedPhotos.removeAt(index);
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],

              const SizedBox(height: 32),

              // Bouton de soumission
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(widget.property == null ? 'Créer la Propriété' : 'Modifier la Propriété'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Affiche le sélecteur de carte Google Maps
  void _showMapsPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Sélectionner la position',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            
            // Maps Picker
            Expanded(
              child: GoogleMapsPicker(
                onLocationSelected: (location, address) {
                  setState(() {
                    _latitudeController.text = location.latitude.toString();
                    _longitudeController.text = location.longitude.toString();
                    // Si l'adresse est valide, on peut remplir le champ adresse
                    if (address.isNotEmpty && _addressController.text.isEmpty) {
                      _addressController.text = address;
                    }
                  });
                  Navigator.pop(context);
                  _showPositionConfirmed();
                },
                initialLocation: LatLng(
                  double.tryParse(_latitudeController.text) ?? 6.1725,
                  double.tryParse(_longitudeController.text) ?? 1.2314,
                ),
                mapHeight: double.infinity,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Affiche un message de confirmation de position
  void _showPositionConfirmed() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Position confirmée avec succès!'),
        backgroundColor: Colors.green,
        action: SnackBarAction(
          label: 'OK',
          onPressed: () {},
        ),
      ),
    );
  }

  Future<void> _pickImages() async {
    try {
      // Vérifier les permissions (si supporté)
      try {
        final permissionStatus = await Permission.photos.request();
        
        if (permissionStatus.isDenied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Permission d\'accès aux photos refusée'),
                action: SnackBarAction(
                  label: 'Paramètres',
                  onPressed: () => openAppSettings(),
                ),
              ),
            );
          }
          return;
        }
        
        if (permissionStatus.isPermanentlyDenied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Veuillez activer la permission dans les paramètres'),
                action: SnackBarAction(
                  label: 'Ouvrir',
                  onPressed: () => openAppSettings(),
                ),
              ),
            );
          }
          return;
        }
      } catch (e) {
        // Permission non supportée sur cette plateforme (ex: web), continuer
        debugPrint('Permission photos non supportée: $e');
      }

      final List<XFile> images = await _picker.pickMultiImage(
        imageQuality: 80,
        maxWidth: 1200,
      );
      
      if (images.isNotEmpty) {
        setState(() {
          _selectedPhotos.addAll(images);
        });
      }
    } catch (e) {
      debugPrint('Erreur lors de la sélection des images: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la sélection des images: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Widget sécurisé pour afficher les images
  Widget _buildSafeImage(String path, double width, double height) {
    return FutureBuilder<bool>(
      future: kIsWeb ? Future.value(true) : File(path).exists(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            width: width,
            height: height,
            color: Colors.grey[300],
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasData && snapshot.data == true) {
          return kIsWeb
              ? Image.network(
                  path,
                  fit: BoxFit.cover,
                  width: width,
                  height: height,
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint('Erreur de chargement de l\'image: $error');
                    return _buildImageErrorPlaceholder(width, height);
                  },
                )
              : Image.file(
                  File(path),
                  fit: BoxFit.cover,
                  width: width,
                  height: height,
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint('Erreur de chargement de l\'image: $error');
                    return _buildImageErrorPlaceholder(width, height);
                  },
                );
        }
        
        return _buildImageErrorPlaceholder(width, height);
      },
    );
  }

  Widget _buildImageErrorPlaceholder(double width, double height) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[300],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.broken_image,
            color: Colors.grey.shade500,
            size: 32,
          ),
          const SizedBox(height: 4),
          Text(
            'Image\nnon disponible',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Validation des données
      final price = double.tryParse(_priceController.text);
      if (price == null) throw Exception('Le prix doit être un nombre valide');
      
      final surfaceArea = double.tryParse(_surfaceAreaController.text);
      final latitude = double.tryParse(_latitudeController.text);
      final longitude = double.tryParse(_longitudeController.text);

      final propertyData = <String, dynamic>{
        'catalog_type': _selectedCatalogType,
        'property_type': _selectedPropertyType,
        'operation_type': _selectedOperationType,
        'title': _titleController.text,
        'description': _descriptionController.text,
        'price': price,
        'price_period': _selectedPricePeriod,
        'condition': _selectedCondition,
        'address': _addressController.text,
        'city': _cityController.text,
        'region': _regionController.text,
        'neighborhood': _neighborhoodController.text,
        'owner_matricule': _ownerMatriculeController.text,
        'amenities': _selectedAmenities.toList(),
      };

      // Ajouter les champs optionnels seulement s'ils ne sont pas null
      final bedrooms = int.tryParse(_bedroomsController.text);
      if (bedrooms != null) {
        propertyData['bedrooms'] = bedrooms;
      }
      final bathrooms = int.tryParse(_bathroomsController.text);
      if (bathrooms != null) {
        propertyData['bathrooms'] = bathrooms;
      }
      if (surfaceArea != null) {
        propertyData['surface_area'] = surfaceArea;
      }
      final floors = int.tryParse(_floorsController.text);
      if (floors != null) {
        propertyData['floors'] = floors;
      }
      if (latitude != null) {
        propertyData['latitude'] = latitude;
      }
      if (longitude != null) {
        propertyData['longitude'] = longitude;
      }

      final user = context.read<AuthProvider>().user;
      bool success = false;
      String? errorMessage;

      if (user?.isAgent ?? false) {
        final agentProvider = context.read<AgentProvider>();
        if (widget.property == null) {
          final createdProperty = await agentProvider.createProperty(propertyData, photos: _selectedPhotos);
          success = createdProperty != null;
          if (success) {
            // Naviguer vers les détails de la propriété créée
            if (mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => PropertyDetailsScreen(property: createdProperty!),
                ),
              );
              return;
            }
          }
        } else {
          success = await agentProvider.updateProperty(widget.property!.id, propertyData);
        }
        errorMessage = agentProvider.errorMessage;
      } else if (user?.isOwner ?? false) {
        final ownerProvider = context.read<OwnerProvider>();
        if (widget.property == null) {
          final createdProperty = await ownerProvider.createProperty(propertyData, photos: _selectedPhotos);
          success = createdProperty != null;
          if (success) {
            // Naviguer vers les détails de la propriété créée
            if (mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => PropertyDetailsScreen(property: createdProperty!),
                ),
              );
              return;
            }
          }
        } else {
          success = await ownerProvider.updateProperty(widget.property!.id, propertyData);
        }
        errorMessage = ownerProvider.errorMessage;
      }

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.property == null
                ? 'Propriété créée avec succès'
                : 'Propriété modifiée avec succès'),
          ),
        );
        Navigator.pop(context);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage ?? 'Erreur lors de la sauvegarde')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}

