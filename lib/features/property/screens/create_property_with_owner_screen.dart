// lib/features/property/screens/create_property_with_owner_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:io';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/agent_provider.dart';
import '../../../core/providers/owner_provider.dart';
import '../../../core/models/property.dart';
import '../../../core/models/user.dart';
import '../../../core/services/agent_service.dart';
import '../../property_details/screens/property_details_screen.dart';
import '../widgets/google_maps_picker.dart';
import '../../../core/services/property_service.dart';

class CreatePropertyWithOwnerScreen extends StatefulWidget {
  const CreatePropertyWithOwnerScreen({super.key});

  @override
  State<CreatePropertyWithOwnerScreen> createState() => _CreatePropertyWithOwnerScreenState();
}

class _CreatePropertyWithOwnerScreenState extends State<CreatePropertyWithOwnerScreen> {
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
  
  // Matricule controller for owner lookup
  final _matriculeController = TextEditingController();

  String? _selectedCatalogType;
  String? _selectedPropertyType;
  String? _selectedOperationType;
  String? _selectedPricePeriod;
  String? _selectedCondition;
  bool _isLoading = false;
  bool _isVerifyingMatricule = false;

  // Owner found by matricule
  int? _foundOwnerId;
  User? _foundOwner;
  String? _matriculeError;
  
  final AgentService _agentService = AgentService();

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
    'residential': ['appartment', 'maison', 'villa', 'studio', 'duplex', 'loft'],
    'commercial': ['bureau', 'boutique', 'entrepôt', 'local_commercial', 'immeuble'],
    'project': ['terrain', 'terrain_constructible', 'terrain_agricole'],
  };
  final List<String> _operationTypes = ['rent', 'sale', 'lease', 'reservation'];
  final List<String> _pricePeriods = ['monthly', 'daily', 'annual'];
  final List<String> _conditions = ['new', 'good', 'average', 'to_renovate'];

  @override
  void initState() {
    super.initState();
    _selectedCatalogType = 'residential';
    _selectedOperationType = 'sale';
    _selectedPricePeriod = 'monthly';
    _selectedCondition = 'good';
    _cityController.text = 'Lomé';
    _regionController.text = 'Maritime';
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
    _matriculeController.dispose();
    super.dispose();
  }

  /// Verify owner by matricule
  Future<void> _verifyOwnerByMatricule() async {
    final matricule = _matriculeController.text.trim();
    
    if (matricule.isEmpty) {
      setState(() {
        _matriculeError = 'Veuillez entrer un matricule';
        _foundOwner = null;
        _foundOwnerId = null;
      });
      return;
    }

    setState(() {
      _isVerifyingMatricule = true;
      _matriculeError = null;
    });

    try {
      final owner = await _agentService.getOwnerByMatricule(matricule);
      
      if (mounted) {
        setState(() {
          _isVerifyingMatricule = false;
          if (owner != null) {
            _foundOwner = owner;
            _foundOwnerId = owner.id;
            _matriculeError = null;
          } else {
            _foundOwner = null;
            _foundOwnerId = null;
            _matriculeError = 'Aucun propriétaire trouvé avec ce matricule';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isVerifyingMatricule = false;
          _matriculeError = 'Erreur lors de la vérification du matricule';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final isAgent = user?.isAgent == true;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter une Propriété'),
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
              // MATRICULE INPUT (MANDATORY FOR AGENTS)
              if (isAgent) ...[
                const Text(
                  'Matricule du Propriétaire *',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 8),
                
                // Info card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue[700], size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Entrez le matricule du propriétaire pour associer la propriété.',
                          style: TextStyle(color: Colors.blue[800], fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                
                // Matricule input field
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _matriculeController,
                        decoration: const InputDecoration(
                          labelText: 'Matricule du propriétaire',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.badge),
                          hintText: 'Ex: MAT-001',
                        ),
                        onChanged: (_) {
                          // Clear error when user types
                          if (_matriculeError != null) {
                            setState(() {
                              _matriculeError = null;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _isVerifyingMatricule ? null : _verifyOwnerByMatricule,
                      icon: _isVerifyingMatricule
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_circle, size: 18),
                      label: const Text('Vérifier'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                    ),
                  ],
                ),
                
                // Error message
                if (_matriculeError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _matriculeError!,
                      style: TextStyle(color: Colors.red[700], fontSize: 12),
                    ),
                  ),
                
                // Owner found card
                if (_foundOwner != null)
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green[300]!),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.green,
                          child: Text(
                            '${(_foundOwner!.firstName ?? '').isEmpty ? '?' : _foundOwner!.firstName![0]}${(_foundOwner!.lastName ?? '').isEmpty ? '?' : _foundOwner!.lastName![0]}',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_foundOwner!.firstName ?? ''} ${_foundOwner!.lastName ?? ''}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                  _foundOwner!.email,
                                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.check_circle, color: Colors.green, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Matricule vérifié',
                                    style: TextStyle(color: Colors.green[700], fontSize: 12),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                
                const SizedBox(height: 24),
              ],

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
              const Text("Type d'Opération", style: TextStyle(fontWeight: FontWeight.bold)),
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
                  hintText: "Titre de l'annonce",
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

              // Coordonnées GPS avec Google Maps
              const Text('Coordonnées GPS', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              
              // Google Maps Picker Widget
              GoogleMapsPicker(
                onLocationSelected: (location, address) {
                  setState(() {
                    _latitudeController.text = location.latitude.toString();
                    _longitudeController.text = location.longitude.toString();
                    // Optionally update address field if needed
                    if (address.isNotEmpty && address != 'Adresse non disponible') {
                      _addressController.text = address;
                    }
                  });
                },
                initialLocation: _latitudeController.text.isNotEmpty && _longitudeController.text.isNotEmpty
                    ? LatLng(
                        double.tryParse(_latitudeController.text) ?? 6.1725,
                        double.tryParse(_longitudeController.text) ?? 1.2314,
                      )
                    : null,
              ),
              
              const SizedBox(height: 16),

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
                      : const Text('Créer la Propriété'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImages() async {
    try {
      if (!kIsWeb) {
        final permissionStatus = await Permission.photos.request();
        
        if (permissionStatus.isDenied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text("Permission d'accès aux photos refusée"),
                action: SnackBarAction(
                  label: 'Paramètres',
                  onPressed: () => openAppSettings(),
                ),
              ),
            );
          }
          return;
        }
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
                    return _buildImageErrorPlaceholder(width, height);
                  },
                )
              : Image.file(
                  File(path),
                  fit: BoxFit.cover,
                  width: width,
                  height: height,
                  errorBuilder: (context, error, stackTrace) {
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
    final user = context.read<AuthProvider>().user;
    
    // Validate owner selection for agents
    if (user?.isAgent == true) {
      if (_foundOwnerId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez vérifier le matricule du propriétaire'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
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
        'amenities': _selectedAmenities.toList(),
        'currency': 'XOF', // Ajout de la devise par défaut
        'is_available': true, // Par défaut disponible à la création
      };

      // Calcul automatique du score d'étoiles
      propertyData['star_rating'] = PropertyService.calculateStarsFromPropertyData(propertyData);

      // Add owner_id for agents (from verified matricule)
      if (user?.isAgent == true && _foundOwnerId != null) {
        propertyData['owner_id'] = _foundOwnerId;
      }

      final bedrooms = int.tryParse(_bedroomsController.text);
      if (bedrooms != null) propertyData['bedrooms'] = bedrooms;
      
      final bathrooms = int.tryParse(_bathroomsController.text);
      if (bathrooms != null) propertyData['bathrooms'] = bathrooms;
      
      if (surfaceArea != null) propertyData['surface_area'] = surfaceArea;
      
      final floors = int.tryParse(_floorsController.text);
      if (floors != null) propertyData['floors'] = floors;
      
      if (latitude != null) propertyData['latitude'] = latitude;
      if (longitude != null) propertyData['longitude'] = longitude;

      Property? createdProperty;
      String? errorMessage;

      if (user?.isAgent ?? false) {
        final agentProvider = context.read<AgentProvider>();
        createdProperty = await agentProvider.createProperty(propertyData, photos: _selectedPhotos);
        errorMessage = agentProvider.errorMessage;
      } else if (user?.isOwner ?? false) {
        final ownerProvider = context.read<OwnerProvider>();
        createdProperty = await ownerProvider.createProperty(propertyData, photos: _selectedPhotos);
        errorMessage = ownerProvider.errorMessage;
      }

      if (createdProperty != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Propriété créée avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        // Naviguer vers les détails de la propriété créée
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PropertyDetailsScreen(property: createdProperty!),
          ),
        );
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
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}

