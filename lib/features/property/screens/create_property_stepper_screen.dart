// lib/features/property/screens/create_property_stepper_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/agent_provider.dart';
import '../../../core/providers/owner_provider.dart';
import '../../../core/models/property.dart';
import 'create_property_screen.dart';
import '../../property_details/screens/property_details_screen.dart';

class CreatePropertyStepperScreen extends StatefulWidget {
  final Property? property;

  const CreatePropertyStepperScreen({super.key, this.property});

  @override
  State<CreatePropertyStepperScreen> createState() => _CreatePropertyStepperScreenState();
}

class _CreatePropertyStepperScreenState extends State<CreatePropertyStepperScreen> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();

  // Controllers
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

  // Step 1: Basic Info
  String? _selectedCatalogType;
  String? _selectedPropertyType;
  String? _selectedOperationType;
  String? _selectedPricePeriod;
  String? _selectedCondition;

  // Step 3: Construction & Features
  String? _selectedWallType;
  String? _selectedRoofType;
  String? _selectedWindowType;
  String? _selectedFloorType;
  String? _selectedWaterSupply;
  String? _selectedElectricity;
  String? _selectedCoolingSystem;
  String? _selectedSecurityType;
  String? _selectedFenceType;
  String? _selectedLocationType;
  String? _selectedMarketValue;
  bool _hasManagement = false;

  // Step 4: Amenities
  final Set<String> _selectedAmenities = {};

  // Photos
  final List<XFile> _selectedPhotos = [];
  final List<String> _existingPhotoUrls = [];
  final ImagePicker _picker = ImagePicker();

  bool _isLoading = false;

  // Options
  final List<String> _catalogTypes = ['residential', 'commercial', 'project'];
  final Map<String, List<String>> _propertyTypesByCatalog = {
    'residential': ['appartement', 'maison', 'villa', 'studio', 'duplex', 'loft'],
    'commercial': ['bureau', 'boutique', 'entrepôt', 'local_commercial', 'immeuble'],
    'project': ['terrain', 'terrain_constructible', 'terrain_agricole'],
  };

  // Mapping des types de propriété (Français -> Anglais pour l'API)
  final List<String> _operationTypes = ['rent', 'sale', 'lease', 'reservation'];
  final List<String> _pricePeriods = ['monthly', 'daily', 'annual'];
  final List<String> _conditions = ['new', 'good', 'average', 'to_renovate'];

  // Construction options
  final List<String> _wallTypes = ['béton_armé', 'brique', 'moellon', 'bois', 'autre'];
  final List<String> _roofTypes = ['tuiles', 'bac_acier', 'tôle', 'toit_terrasse', 'ardoise'];
  final List<String> _windowTypes = ['alu_pvc', 'double_vitrage', 'simple_vitrage', 'bois', 'sans'];
  final List<String> _floorTypes = ['carrelage_luxe', 'carrelage', 'marbre', 'ciment', 'parquet', 'carrelage_semi'];

  // Services options
  final List<String> _waterSupplyOptions = ['tde_forage_chauffe_eau', 'tde_forage', 'forage_seul', 'tde_seul', 'aucun'];
  final List<String> _electricityOptions = ['normes_internationales', 'standard', 'irrégulier', 'aucun'];
  final List<String> _coolingOptions = ['climatisation', 'ventilateur', 'aucun'];

  // Security options
  final List<String> _securityOptions = ['agent_camera', 'gardien', 'camera_seule', 'autre', 'aucun'];
  final List<String> _fenceOptions = ['electronique', 'murs_normaux', 'grillage', 'aucun'];

  // Location options
  final List<String> _locationTypes = ['residentiel', 'commercial', 'mixte', 'industriel'];
  final List<String> _marketValues = ['tres_elevee', 'elevee', 'moyenne', 'faible'];

  final List<String> _availableAmenities = [
    'garage', 'cuisine_equipee', 'balcon', 'climatisation', 'piscine',
    'jardin', 'security', 'elevator', 'furnished', 'internet',
    'water_included', 'electricity_included', 'parking', 'guard', 'terrasse'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.property != null) {
      _loadPropertyData();
    } else {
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
    String condition = property.condition;
    if (condition == 'renovation_needed') condition = 'to_renovate';
    _selectedCondition = condition;
    _selectedAmenities.clear();
    _selectedAmenities.addAll(Set.from(property.amenities));
    _selectedPhotos.clear();
    _existingPhotoUrls.clear();
    if (property.photos.isNotEmpty) {
      _existingPhotoUrls.addAll(property.photos);
    }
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
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  /// Calcule le score ORIZON en temps réel
  Map<String, dynamic> _calculateOrizonScore() {
    int comfortScore = 0;
    int securityScore = 0;
    int accessibilityScore = 0;
    int managementScore = 0;

    // Comfort score (45 max)
    if (_selectedWallType == 'béton_armé') comfortScore += 10;
    if (_selectedRoofType == 'tuiles' || _selectedRoofType == 'bac_acier') comfortScore += 5;
    if (_selectedWindowType == 'alu_pvc' || _selectedWindowType == 'double_vitrage') comfortScore += 5;
    if (_selectedFloorType == 'carrelage_luxe' || _selectedFloorType == 'marbre') comfortScore += 10;

    if (_selectedWaterSupply == 'tde_forage_chauffe_eau') comfortScore += 15;
    if (_selectedElectricity == 'normes_internationales') comfortScore += 5;
    if (_selectedCoolingSystem == 'climatisation') comfortScore += 5;

    // Security score (18 max)
    if (_selectedSecurityType == 'agent_camera') {
      securityScore += 13;
    } else if (_selectedSecurityType == 'gardien') {
      securityScore += 8;
    }
    if (_selectedFenceType == 'electronique') {
      securityScore += 5;
    }

    // Accessibility score (18 max)
    if (_selectedLocationType == 'residentiel') {
      accessibilityScore += 10;
    }
    if (_selectedMarketValue == 'tres_elevee' || _selectedMarketValue == 'elevee') {
      accessibilityScore += 8;
    }

    // Management score (5 max)
    if (_hasManagement) managementScore += 5;

    final totalScore = comfortScore + securityScore + accessibilityScore + managementScore;

    // Calculate stars
    int stars = 1;
    if (totalScore >= 100) stars = 5;
    else if (totalScore >= 75) stars = 4;
    else if (totalScore >= 50) stars = 3;
    else if (totalScore >= 30) stars = 2;

    return {
      'comfort_score': comfortScore,
      'security_score': securityScore,
      'accessibility_score': accessibilityScore,
      'management_score': managementScore,
      'total_score': totalScore,
      'stars': stars,
    };
  }

  Widget _buildScoreCard() {
    final score = _calculateOrizonScore();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return Icon(
                  index < score['stars'] ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 36,
                );
              }),
            ),
            const SizedBox(height: 12),
            Text(
              '${score['total_score']} points',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: _getScoreColor(score['total_score']),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _getScoreLabel(score['total_score']),
              style: TextStyle(
                fontSize: 16,
                color: _getScoreColor(score['total_score']),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            _buildScoreBreakdown(score),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreBreakdown(Map<String, dynamic> score) {
    final categories = [
      ('Confort', score['comfort_score'], 45, Colors.blue),
      ('Sécurité', score['security_score'], 18, Colors.red),
      ('Accessibilité', score['accessibility_score'], 18, Colors.green),
      ('Gestion', score['management_score'], 5, Colors.orange),
    ];

    return Column(
      children: categories.map((cat) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              SizedBox(
                width: 100,
                child: Text(cat.$1, style: const TextStyle(fontWeight: FontWeight.w500)),
              ),
              Expanded(
                child: LinearProgressIndicator(
                  value: cat.$2 / cat.$3,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(cat.$4),
                  minHeight: 8,
                ),
              ),
              const SizedBox(width: 8),
              Text('${cat.$2}/${cat.$3}', style: const TextStyle(fontSize: 12)),
            ],
          ),
        );
      }).toList(),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 75) return Colors.green;
    if (score >= 50) return Colors.blue;
    if (score >= 30) return Colors.orange;
    return Colors.red;
  }

  String _getScoreLabel(int score) {
    if (score >= 100) return 'Premium ★★★★★';
    if (score >= 75) return 'Haut standing ★★★★☆';
    if (score >= 50) return 'Standard ★★★☆☆';
    if (score >= 30) return 'Economique ★★☆☆☆';
    return 'Basique ★☆☆☆☆';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.property == null ? 'Nouvelle Propriété' : 'Modifier la Propriété'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: Stepper(
          currentStep: _currentStep,
          onStepContinue: _currentStep < 6 ? () => setState(() => _currentStep += 1) : _submitForm,
          onStepCancel: _currentStep > 0 ? () => setState(() => _currentStep -= 1) : null,
          onStepTapped: (step) => setState(() => _currentStep = step),
          controlsBuilder: (context, details) {
            return Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: details.onStepCancel,
                        child: const Text('Retour'),
                      ),
                    ),
                  if (_currentStep > 0) const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : (_currentStep < 6 ? details.onStepContinue : _submitForm),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_currentStep < 6 ? 'Suivant' : 'Enregistrer'),
                    ),
                  ),
                ],
              ),
            );
          },
          steps: [
            // STEP 1: Catalogue et Type
            Step(
              title: const Text('Type'),
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    value: _selectedCatalogType,
                    decoration: const InputDecoration(labelText: 'Type de Catalogue'),
                    items: _catalogTypes.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type.toUpperCase()),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCatalogType = value;
                        _selectedPropertyType = null;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedPropertyType,
                    decoration: const InputDecoration(labelText: 'Type de Propriété'),
                    items: (_propertyTypesByCatalog[_selectedCatalogType] ?? []).map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type.replaceAll('_', ' ').capitalize()),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedPropertyType = value),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedOperationType,
                    decoration: const InputDecoration(labelText: "Type d'Opération"),
                    items: _operationTypes.map((type) {
                      return DropdownMenuItem(value: type, child: Text(type.capitalize()));
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedOperationType = value),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedCondition,
                    decoration: const InputDecoration(labelText: 'État'),
                    items: _conditions.map((condition) {
                      return DropdownMenuItem(value: condition, child: Text(condition.capitalize()));
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedCondition = value),
                  ),
                ],
              ),
              isActive: _currentStep >= 0,
            ),

            // STEP 2: Informations générales
            Step(
              title: const Text('Infos'),
              content: Column(
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Titre'),
                    validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Prix (FCFA)'),
                    validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedPricePeriod,
                    decoration: const InputDecoration(labelText: 'Période de Prix'),
                    items: _pricePeriods.map((period) {
                      return DropdownMenuItem(value: period, child: Text(period.capitalize()));
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedPricePeriod = value),
                  ),
                ],
              ),
              isActive: _currentStep >= 1,
            ),

            // STEP 3: CARACTÉRISTIQUES DÉTAILLÉES (NOUVEAU - AVEC SCORE ORIZON)
            Step(
              title: const Text('Caractéristiques'),
              subtitle: const Text('Score ORIZON en temps réel'),
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Score Card
                  _buildScoreCard(),
                  const SizedBox(height: 20),

                  // Construction Section
                  _buildSectionTitle('Construction'),
                  _buildDropdown('Type de murs', _selectedWallType, _wallTypes, (v) => setState(() => _selectedWallType = v)),
                  _buildDropdown('Type de toit', _selectedRoofType, _roofTypes, (v) => setState(() => _selectedRoofType = v)),
                  _buildDropdown('Type de fenêtres', _selectedWindowType, _windowTypes, (v) => setState(() => _selectedWindowType = v)),
                  _buildDropdown('Type de sol', _selectedFloorType, _floorTypes, (v) => setState(() => _selectedFloorType = v)),

                  const SizedBox(height: 16),

                  // Services Section
                  _buildSectionTitle('Services'),
                  _buildDropdown('Alimentation en eau', _selectedWaterSupply, _waterSupplyOptions, (v) => setState(() => _selectedWaterSupply = v)),
                  _buildDropdown('Électricité', _selectedElectricity, _electricityOptions, (v) => setState(() => _selectedElectricity = v)),
                  _buildDropdown('Système de climatisation', _selectedCoolingSystem, _coolingOptions, (v) => setState(() => _selectedCoolingSystem = v)),

                  const SizedBox(height: 16),

                  // Sécurité Section
                  _buildSectionTitle('Sécurité'),
                  _buildDropdown('Type de sécurité', _selectedSecurityType, _securityOptions, (v) => setState(() => _selectedSecurityType = v)),
                  _buildDropdown('Type de clôture', _selectedFenceType, _fenceOptions, (v) => setState(() => _selectedFenceType = v)),

                  const SizedBox(height: 16),

                  // Localisation Section
                  _buildSectionTitle('Localisation'),
                  _buildDropdown('Type de quartier', _selectedLocationType, _locationTypes, (v) => setState(() => _selectedLocationType = v)),
                  _buildDropdown('Valeur du marché', _selectedMarketValue, _marketValues, (v) => setState(() => _selectedMarketValue = v)),

                  const SizedBox(height: 16),

                  // Gestion
                  SwitchListTile(
                    title: const Text('Gestion de propriété disponible'),
                    subtitle: const Text('Service de gestion immobilière'),
                    value: _hasManagement,
                    onChanged: (value) => setState(() => _hasManagement = value),
                  ),
                ],
              ),
              isActive: _currentStep >= 2,
            ),

            // STEP 4: Équipements
            Step(
              title: const Text('Équipements'),
              content: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableAmenities.map((amenity) {
                  return FilterChip(
                    label: Text(amenity.replaceAll('_', ' ').capitalize()),
                    selected: _selectedAmenities.contains(amenity),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) _selectedAmenities.add(amenity);
                        else _selectedAmenities.remove(amenity);
                      });
                    },
                  );
                }).toList(),
              ),
              isActive: _currentStep >= 3,
            ),

            // STEP 5: Localisation
            Step(
              title: const Text('Localisation'),
              content: Column(
                children: [
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(labelText: 'Adresse'),
                    validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _cityController,
                          decoration: const InputDecoration(labelText: 'Ville'),
                          validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _regionController,
                          decoration: const InputDecoration(labelText: 'Région'),
                          validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _neighborhoodController,
                    decoration: const InputDecoration(labelText: 'Quartier'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _latitudeController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Latitude', hintText: '6.1725'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _longitudeController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Longitude', hintText: '1.2314'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _bedroomsController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Chambres'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _bathroomsController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Salles de bain'),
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
                          decoration: const InputDecoration(labelText: 'Surface (m²)'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _floorsController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Étages'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              isActive: _currentStep >= 4,
            ),

            // STEP 6: Photos
            Step(
              title: const Text('Photos'),
              content: Column(
                children: [
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: _pickImages,
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Sélectionner'),
                      ),
                      const SizedBox(width: 16),
                      Text('${_existingPhotoUrls.length + _selectedPhotos.length} photo(s)'),
                    ],
                  ),
                  // Show existing photos (from edit mode)
                  if (_existingPhotoUrls.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text('Photos actuelles:', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _existingPhotoUrls.length,
                        itemBuilder: (context, index) {
                          return Container(
                            width: 100,
                            margin: const EdgeInsets.only(right: 8),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    _existingPhotoUrls[index],
                                    fit: BoxFit.cover,
                                    width: 100,
                                    height: 100,
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () => setState(() => _existingPhotoUrls.removeAt(index)),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.close, size: 16, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  // Show new selected photos
                  if (_selectedPhotos.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    if (_existingPhotoUrls.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Text('Nouvelles photos:', style: TextStyle(fontWeight: FontWeight.w500)),
                    ],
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
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: kIsWeb
                                      ? Image.network(
                                          _selectedPhotos[index].path,
                                          fit: BoxFit.cover,
                                          width: 100,
                                          height: 100,
                                        )
                                      : Image.file(
                                          File(_selectedPhotos[index].path),
                                          fit: BoxFit.cover,
                                          width: 100,
                                          height: 100,
                                        ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () => setState(() => _selectedPhotos.removeAt(index)),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.close, size: 16, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
              isActive: _currentStep >= 5,
            ),

            // STEP 7: Récapitulatif
            Step(
              title: const Text('Résumé'),
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Titre: ${_titleController.text}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text('Type: ${_selectedCatalogType} / ${_selectedPropertyType}'),
                          Text('Opération: ${_selectedOperationType}'),
                          Text('Prix: ${_priceController.text} FCFA'),
                          Text('Adresse: ${_addressController.text}, ${_cityController.text}'),
                          if (_selectedAmenities.isNotEmpty)
                            Text('Équipements: ${_selectedAmenities.length} sélectionnés'),
                          const SizedBox(height: 12),
                          _buildScoreCard(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              isActive: _currentStep >= 6,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, String? value, List<String> options, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(labelText: label),
        items: options.map((option) {
          return DropdownMenuItem(
            value: option,
            child: Text(option.replaceAll('_', ' ').capitalize()),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Future<void> _pickImages() async {
    try {
      final permissionStatus = await Permission.photos.request();
      if (permissionStatus.isDenied || permissionStatus.isPermanentlyDenied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Permission requise pour les photos')),
          );
        }
        return;
      }

      final List<XFile> images = await _picker.pickMultiImage(
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (images.isNotEmpty) {
        setState(() => _selectedPhotos.addAll(images));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final price = double.tryParse(_priceController.text);
      if (price == null) throw Exception('Prix invalide');

      final surfaceArea = double.tryParse(_surfaceAreaController.text);
      final latitude = double.tryParse(_latitudeController.text);
      final longitude = double.tryParse(_longitudeController.text);

      // Construire les données de caractéristiques détaillées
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
        // Caractéristiques détaillées
        'construction': {
          'wall_type': _selectedWallType,
          'roof_type': _selectedRoofType,
          'window_type': _selectedWindowType,
          'floor_type': _selectedFloorType,
        },
        'services': {
          'water_supply': _selectedWaterSupply,
          'electricity': _selectedElectricity,
          'cooling_system': _selectedCoolingSystem,
        },
        'security': {
          'security_type': _selectedSecurityType,
          'fence_type': _selectedFenceType,
        },
        'location': {
          'location_type': _selectedLocationType,
          'market_value': _selectedMarketValue,
        },
        'has_management': _hasManagement,
      };

      // Ajouter les champs optionnels
      final bedrooms = int.tryParse(_bedroomsController.text);
      if (bedrooms != null) propertyData['bedrooms'] = bedrooms;
      final bathrooms = int.tryParse(_bathroomsController.text);
      if (bathrooms != null) propertyData['bathrooms'] = bathrooms;
      if (surfaceArea != null) propertyData['surface_area'] = surfaceArea;
      final floors = int.tryParse(_floorsController.text);
      if (floors != null) propertyData['floors'] = floors;
      if (latitude != null) propertyData['latitude'] = latitude;
      if (longitude != null) propertyData['longitude'] = longitude;

      final user = context.read<AuthProvider>().user;
      Property? createdProperty;
      bool success = false;

      if (user?.isAgent ?? false) {
        final agentProvider = context.read<AgentProvider>();
        if (widget.property == null) {
          createdProperty = await agentProvider.createProperty(propertyData, photos: _selectedPhotos);
        } else {
          success = await agentProvider.updateProperty(widget.property!.id, propertyData);
        }
      } else if (user?.isOwner ?? false) {
        final ownerProvider = context.read<OwnerProvider>();
        if (widget.property == null) {
          createdProperty = await ownerProvider.createProperty(propertyData, photos: _selectedPhotos);
        } else {
          success = await ownerProvider.updateProperty(widget.property!.id, propertyData);
        }
      }

      if (createdProperty != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Créée avec succès')),
        );
        // Naviguer vers les détails de la propriété créée
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PropertyDetailsScreen(property: createdProperty!),
          ),
        );
      } else if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Modifiée avec succès')),
        );
        Navigator.pop(context);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de la sauvegarde')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

