import 'api_service.dart';
import '../models/property.dart';
import '../models/commission.dart';
import '../models/territory.dart';
import '../models/user.dart';
import 'package:image_picker/image_picker.dart';

class AgentService {
  // Get agent dashboard
  Future<Map<String, dynamic>> getDashboard() async {
    try {
      final response = await ApiService.get('/agent/dashboard');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return data['data'];
        }
      }

      return {};
    } catch (e) {
      return {};
    }
  }

// Get agent's properties
  Future<List<Property>> getProperties({String? status, int page = 1}) async {
    try {
      final response = await ApiService.get('/agent/properties', params: {
        if (status != null) 'status': status,
        'page': page,
      });


      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          // Le format est paginé: { "success": true, "data": { "current_page": 1, "data": [...], ... } }
          final dataMap = data['data'] as Map<String, dynamic>;
          final propertiesList = dataMap['data'] as List?;
          
          if (propertiesList != null) {
            return propertiesList
                .where((json) => json != null && json is Map<String, dynamic>)
                .map((json) => Property.fromJson(_convertApiJsonToPropertyJson(json as Map<String, dynamic>)))
                .toList();
          }
        }
      }

      return [];
    } catch (e) {

      return [];
    }
  }

  // Convertir le format API au format attendu par Property.fromJson
  Map<String, dynamic> _convertApiJsonToPropertyJson(Map<String, dynamic> data) {
    // Extraire les photos de manière sécurisée
    List<String> photos = [];
    String mainPhotoUrl = '';
    
    try {
      final photosList = data['photos'] as List?;
      if (photosList != null && photosList.isNotEmpty) {
        photos = photosList
            .where((p) => p != null && p['photo_url'] != null)
            .map((p) => p['photo_url'] as String)
            .toList();
        // Trouver la photo principale
        final mainPhoto = photosList.firstWhere(
          (p) => p['is_main'] == true,
          orElse: () => photosList[0],
        );
        if (mainPhoto != null && mainPhoto['photo_url'] != null) {
          mainPhotoUrl = mainPhoto['photo_url'] as String;
        }
        if (mainPhotoUrl.isEmpty && photos.isNotEmpty) {
          mainPhotoUrl = photos[0];
        }
      }
    } catch (e) {

      photos = [];
    }
    
    // Parser owner
    String? ownerName;
    String? ownerPhone;
    int ownerId = 0;
    
    try {
      final owner = data['owner'] as Map<String, dynamic>?;
      if (owner != null) {
        ownerId = owner['id'] ?? 0;
        final firstName = owner['first_name'] ?? '';
        final lastName = owner['last_name'] ?? '';
        ownerName = '$firstName $lastName'.trim();
        if (ownerName.isEmpty) ownerName = null;
        ownerPhone = owner['phone'];
      }
    } catch (e) {
      ownerName = null;
      ownerPhone = null;
      ownerId = 0;
    }
    
    return {
      'id': data['id'] ?? 0,
      'title': data['title'] ?? '',
      'description': data['description'] ?? '',
      'catalog_type': data['catalog_type'] ?? 'residential',
      'property_type': data['property_type'] ?? 'apartment',
      'operation_type': data['operation_type'] ?? 'rent',
      'price': data['price'] ?? 0,
      'currency': data['currency'] ?? 'XOF',
      'price_period': data['price_period'],
      'condition': data['condition'] ?? 'good',
      'address': data['address'] ?? '',
      'city': data['city'] ?? '',
      'region': data['region'] ?? '',
      'neighborhood': data['neighborhood'],
      'latitude': data['latitude'] ?? 0.0,
      'longitude': data['longitude'] ?? 0.0,
      'bedrooms': data['bedrooms'],
      'bathrooms': data['bathrooms'],
      'surface_area': data['surface_area'],
      'floors': data['floors'],
      'star_rating': data['star_rating'] ?? 0,
      'main_photo_url': mainPhotoUrl,
      'photos': photos,
      'amenities': data['amenities'] ?? [],
      'owner_id': ownerId,
      'owner_name': ownerName,
      'owner_phone': ownerPhone,
      'is_available': data['availability_status'] == 'available',
      'is_featured': data['is_featured'] ?? false,
      'status': data['status'] ?? 'pending',
      'created_at': data['created_at'],
      'updated_at': data['updated_at'],
    };
  }

  // Create property
  Future<Property> createProperty(Map<String, dynamic> data, {List<XFile>? photos}) async {
    try {
      final response = photos != null && photos.isNotEmpty
          ? await ApiService.uploadProperty('/agent/properties', data, photos)
          : await ApiService.post('/agent/properties', data: data);

      if (response.statusCode == 201) {
        final responseData = response.data;
        if (responseData['success']) {
          return Property.fromJson(responseData['data']);
        }
      }

      throw Exception('Erreur lors de la création du bien');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Update property
  Future<Property> updateProperty(int propertyId, Map<String, dynamic> data) async {
    try {
      final response = await ApiService.put('/agent/properties/$propertyId', data: data);

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData['success']) {
          return Property.fromJson(responseData['data']);
        }
      }

      throw Exception('Erreur lors de la mise à jour du bien');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Delete property
  Future<bool> deleteProperty(int propertyId) async {
    try {
      final response = await ApiService.delete('/agent/properties/$propertyId');

      if (response.statusCode == 200) {
        final data = response.data;
        return data['success'] ?? false;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  // Get agent commissions - retourne un Map avec 'commissions' et 'summary'
  Future<Map<String, dynamic>> getCommissions({String? status, int page = 1}) async {
    try {
      final response = await ApiService.get('/agent/commissions', params: {
        if (status != null) 'status': status,
        'page': page,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          final commissions = (data['data'] as List)
              .map((json) => Commission.fromJson(json))
              .toList();
          
          // Récupérer aussi le résumé
          CommissionSummary? summary;
          try {
            final summaryResponse = await ApiService.get('/agent/commissions/summary');
            if (summaryResponse.statusCode == 200 && summaryResponse.data['success']) {
              summary = CommissionSummary.fromJson(summaryResponse.data['data']);
            }
          } catch (e) {
            // Ignorer les erreurs de summary
            summary = null;
          }

          return {
            'commissions': commissions,
            'summary': summary,
          };
        }
      }

      return {'commissions': [], 'summary': null};
    } catch (e) {
      return {'commissions': [], 'summary': null};
    }
  }

  // Get agent commission summary
  Future<CommissionSummary?> getCommissionSummary() async {
    try {
      final response = await ApiService.get('/agent/commissions/summary');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return CommissionSummary.fromJson(data['data']);
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // Get agent territories - retourne List<Territory>
  Future<List<Territory>> getTerritories() async {
    try {
      final response = await ApiService.get('/agent/territories');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return (data['data'] as List)
              .map((json) => Territory.fromJson(json))
              .toList();
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // Add territory
  Future<Map<String, dynamic>> addTerritory(Map<String, dynamic> data) async {
    try {
      final response = await ApiService.post('/agent/territories', data: data);

      if (response.statusCode == 201) {
        final responseData = response.data;
        return {
          'success': responseData['success'] ?? false,
          'message': responseData['message'],
          'data': responseData['data'],
        };
      }

      return {'success': false, 'message': 'Erreur lors de l\'ajout du territoire'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Update territory
  Future<Map<String, dynamic>> updateTerritory(int territoryId, Map<String, dynamic> data) async {
    try {
      final response = await ApiService.put('/agent/territories/$territoryId', data: data);

      if (response.statusCode == 200) {
        final responseData = response.data;
        return {
          'success': responseData['success'] ?? false,
          'message': responseData['message'],
        };
      }

      return {'success': false, 'message': 'Erreur lors de la mise à jour du territoire'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Delete territory
  Future<bool> deleteTerritory(int territoryId) async {
    try {
      final response = await ApiService.delete('/agent/territories/$territoryId');

      if (response.statusCode == 200) {
        final data = response.data;
        return data['success'] ?? false;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  // Get performance report
  Future<Map<String, dynamic>> getPerformanceReport({String? period}) async {
    try {
      final response = await ApiService.get('/agent/performance', params: {
        if (period != null) 'period': period,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return data['data'];
        }
      }

      return {};
    } catch (e) {
      return {};
    }
  }

  // Calculate property score
  Map<String, dynamic> calculatePropertyScore(Map<String, dynamic> propertyData) {
    int comfortScore = 0;
    int securityScore = 0;
    int accessibilityScore = 0;
    int managementScore = 0;

    // Comfort score (45 max)
    final construction = propertyData['construction'] ?? {};
    if (construction['wall_type'] == 'béton_armé') comfortScore += 10;
    if (construction['roof_type'] == 'tuiles' || construction['roof_type'] == 'bac_acier') comfortScore += 5;
    if (construction['window_type'] == 'alu_pvc' || construction['window_type'] == 'double_vitrage') comfortScore += 5;
    if (construction['floor_type'] == 'carrelage_luxe' || construction['floor_type'] == 'marbre') comfortScore += 10;

    final services = propertyData['services'] ?? {};
    if (services['water_supply'] == 'tde_forage_chauffe_eau') comfortScore += 15;
    if (services['electricity'] == 'normes_internationales') comfortScore += 5;
    if (services['cooling_system'] == 'climatisation') comfortScore += 5;

    // Security score (13 max)
    final security = propertyData['security'] ?? {};
    if (security['security_type'] == 'agent_camera') {
      securityScore += 13;
    } else if (security['security_type'] == 'gardien') {
      securityScore += 8;
    }
    if (security['fence_type'] == 'electronique') {
      securityScore += 5;
    }

    // Accessibility score (18 max)
    final location = propertyData['location'] ?? {};
    if (location['location_type'] == 'residentiel') {
      accessibilityScore += 10;
    }
    if (location['market_value'] == 'tres_elevee' || location['market_value'] == 'elevee') {
      accessibilityScore += 8;
    }

    // Management score (5 max)
    if (propertyData['has_management'] == true) managementScore += 5;

    final totalScore = comfortScore + securityScore + accessibilityScore + managementScore;

    // Calculate stars
    int stars = 1;
    if (totalScore >= 100) {
      stars = 5;
    } else if (totalScore >= 75) {
      stars = 4;
    } else if (totalScore >= 50) {
      stars = 3;
    } else if (totalScore >= 30) {
      stars = 2;
    }

    return {
      'comfort_score': comfortScore,
      'security_score': securityScore,
      'accessibility_score': accessibilityScore,
      'management_score': managementScore,
      'total_score': totalScore,
      'stars': stars,
    };
  }

  // ========== OWNER REGISTRATION ==========

  /// Check if an owner already exists by phone or email
  Future<User?> checkExistingOwner({String? phone, String? email}) async {
    try {
      final response = await ApiService.get('/agent/owners/check', params: {
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] && data['data'] != null) {
          return User.fromJson(data['data']);
        }
      }

      return null;
    } catch (e) {

      return null;
    }
  }

  /// Register a new owner (creates user and owner profile)
  /// Returns the created user with their matricule
  Future<User?> registerOwner(Map<String, dynamic> ownerData) async {
    try {
      final response = await ApiService.post('/agent/owners/register', data: ownerData);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data;
        if (data['success'] && data['data'] != null) {
          return User.fromJson(data['data']);
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get list of owners registered by this agent
  Future<List<User>> getRegisteredOwners() async {
    try {
      final response = await ApiService.get('/agent/owners');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          try {
            final dataMap = data['data'] as Map<String, dynamic>;
            if (dataMap['data'] is List) {
              final ownersList = dataMap['data'] as List;
              return ownersList
                  .where((json) => json != null && json is Map<String, dynamic>)
                  .map((json) => User.fromJson(json as Map<String, dynamic>))
                  .toList();
            }
          } catch (e) {

          }
        }
      }

      return [];
    } catch (e) {

      return [];
    }
  }

  /// Get list of owners for agent to select when creating property
  Future<List<User>> getOwnersForAgent() async {
    try {
      final response = await ApiService.get('/agent/owners/for-selection');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          try {
            // Handle both paginated and direct list formats
            List<dynamic> ownersList;
            if (data['data'] is Map<String, dynamic> && data['data']['data'] is List) {
              ownersList = data['data']['data'] as List;
            } else if (data['data'] is List) {
              ownersList = data['data'] as List;
            } else {
              return [];
            }
            
            return ownersList
                .where((json) => json != null && json is Map<String, dynamic>)
                .map((json) => User.fromJson(json as Map<String, dynamic>))
                .toList();
          } catch (e) {

            return [];
          }
        }
      }

      return [];
    } catch (e) {

      return [];
    }
  }

  /// Get owner by matricule
  Future<User?> getOwnerByMatricule(String matricule) async {
    try {
      final response = await ApiService.get('/agent/owners/by-matricule/$matricule');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] && data['data'] != null) {
          return User.fromJson(data['data']);
        }
      }

      return null;
    } catch (e) {

      return null;
    }
  }
}

