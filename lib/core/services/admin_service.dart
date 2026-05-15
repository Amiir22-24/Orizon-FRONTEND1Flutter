import 'api_service.dart';
import '../models/user.dart';
import '../models/property.dart';
import '../models/property_inquiry.dart';
import '../models/property_viewing.dart';
import '../models/admin_report.dart';
import '../models/monthly_growth.dart';
import 'package:image_picker/image_picker.dart';

class AdminService {
  Future<Map<String, dynamic>> getDashboard() async {
    try {
      final response = await ApiService.get('/admin/dashboard/stats');
      return response.data;
    } catch (e) {
      throw Exception('Erreur lors de la récupération du tableau de bord: $e');
    }
  }

  Future<List<User>> getPendingAgents() async {
    try {
      final response = await ApiService.get('/admin/users', params: {'type': 'agent', 'status': 'pending'});
      final data = response.data;
      
      if (data is Map && data['success'] == true) {
        try {
          final usersData = data['data']['users']['data'] as List;
          return usersData.map((json) => User.fromJson(json)).toList();
        } catch (e) {
          if (data['data'] is List) {
            return (data['data'] as List).map((json) => User.fromJson(json)).toList();
          }
        }
      }
      return [];
    } catch (e) {
      throw Exception('Erreur lors de la récupération des agents en attente: $e');
    }
  }

  Future<List<User>> getPendingOwners() async {
    try {
      final response = await ApiService.get('/admin/users', params: {'type': 'owner', 'status': 'pending'});
      final data = response.data;
      
      if (data is Map && data['success'] == true) {
        try {
          final usersData = data['data']['users']['data'] as List;
          return usersData.map((json) => User.fromJson(json)).toList();
        } catch (e) {
          if (data['data'] is List) {
            return (data['data'] as List).map((json) => User.fromJson(json)).toList();
          }
        }
      }
      return [];
    } catch (e) {
      throw Exception('Erreur lors de la récupération des propriétaires en attente: $e');
    }
  }

  Future<Map<String, dynamic>> getPendingValidations({int perPage = 20}) async {
    try {
      final response = await ApiService.get('/admin/pending-validations', params: {'per_page': perPage.toString()});
      final data = response.data;
      
      if (data is Map && data['success'] == true) {
        return {
          'validations': data['data'] ?? [],
          'stats': {
            'total_pending': data['stats']?['total_pending'] ?? 0,
            'total_rejected': data['stats']?['total_rejected'] ?? 0,
            'auto_validated_today': data['stats']?['auto_validated_today'] ?? 0,
          }
        };
      }
      return {
        'validations': [],
        'stats': {'total_pending': 0, 'total_rejected': 0, 'auto_validated_today': 0}
      };
    } catch (e) {
      throw Exception('Erreur lors de la récupération des validations en attente: $e');
    }
  }

  Future<Map<String, dynamic>> validateAgent(int agentId, {String? action, String? notes}) async {
    try {
      final response = await ApiService.put('/admin/users/$agentId/status', data: {
        'status': action == 'approve' ? 'validated' : 'rejected',
        if (notes != null) 'notes': notes,
      });
      return response.data;
    } catch (e) {
      throw Exception('Erreur lors de la validation de l\'agent: $e');
    }
  }

  Future<Map<String, dynamic>> validateOwner(int ownerId, {String? action, String? notes}) async {
    try {
      final response = await ApiService.put('/admin/users/$ownerId/status', data: {
        'status': action == 'approve' ? 'validated' : 'rejected',
        if (notes != null) 'notes': notes,
      });
      return response.data;
    } catch (e) {
      throw Exception('Erreur lors de la validation du propriétaire: $e');
    }
  }

  Future<Map<String, dynamic>> validateProperty(int propertyId, int stars) async {
    try {
      final response = await ApiService.put('/admin/properties/$propertyId/validate', data: {
        'stars': stars,
      });
      return response.data;
    } catch (e) {
      throw Exception('Erreur lors de la validation de la propriété: $e');
    }
  }

  // Helper pour convertir Map<dynamic, dynamic> en Map<String, dynamic>
  Map<String, dynamic> _toStringMap(dynamic map) {
    if (map == null) return {};
    if (map is Map<String, dynamic>) return map;
    if (map is Map) {
      return Map<String, dynamic>.fromEntries(
        map.entries.map((e) => MapEntry(e.key.toString(), e.value)),
      );
    }
    return {};
  }

  Future<List<Property>> getAllProperties({String? status}) async {
    try {
      // Utiliser l'endpoint unique consolidé pour l'admin
      const endpoint = '/admin/properties/all';
      final params = status != null ? {'status': status} : null;

      final response = await ApiService.get(endpoint, params: params);
      final data = response.data;

      
      // Si data est null ou vide
      if (data == null || (data is String && data.isEmpty)) {

        return [];
      }
      
      if (data is Map && data['success'] == true && data['data'] != null) {
        final dataMap = _toStringMap(data['data']);
        if (dataMap['properties'] != null && dataMap['properties']['data'] is List) {
          final propertiesData = dataMap['properties']['data'] as List;
          return propertiesData
              .where((json) => json != null && json is Map)
              .map((json) => Property.fromJson(_convertApiJsonToPropertyJson(_toStringMap(json))))
              .toList();
        }
        if (dataMap['data'] is List) {
          return (dataMap['data'] as List)
              .where((json) => json != null && json is Map)
              .map((json) => Property.fromJson(_convertApiJsonToPropertyJson(_toStringMap(json))))
              .toList();
        }
      }
      return [];
    } catch (e) {


      try {
        print('DEBUG ERROR getAllProperties - Status: ${(e as dynamic).response?.statusCode}');
        print('DEBUG ERROR getAllProperties - Response: ${(e as dynamic).response?.data}');
      } catch (_) {}
      throw Exception('Erreur lors de la récupération des propriétés: $e');
    }
  }

  // Convertir le format API au format attendu par Property.fromJson
  Map<String, dynamic> _convertApiJsonToPropertyJson(dynamic json) {
    final data = json as Map<String, dynamic>;
    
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
        if (photos.isNotEmpty) {
          mainPhotoUrl = photos[0];
        }
      }
    } catch (e) {

      photos = [];
    }
    
return {
      'id': data['id'],
      'title': data['title'],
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
      'main_photo_url': data['main_photo_url'] ?? mainPhotoUrl,
      'photos': photos,
      'amenities': data['amenities'] ?? [],
      'owner_id': data['owner']?['id'] ?? 0,
      'owner_name': data['owner'] != null ? '${data['owner']['first_name']} ${data['owner']['last_name']}' : null,
      'owner_phone': data['owner']?['phone'],
      'agent_id': data['agent']?['id'] ?? data['agent_id'] ?? null,
      'agent_name': data['agent'] != null ? '${data['agent']['first_name']} ${data['agent']['last_name']}' : data['agent_name'] ?? null,
      'is_available': data['availability_status'] == 'available',
      'is_featured': data['is_featured'] ?? false,
      'status': data['status'] ?? 'pending',
      'created_at': data['created_at'],
      'updated_at': data['updated_at'],
      'quality_score': data['quality_score'],
      'quality_label': data['quality_label'],
      'was_auto_validated': data['was_auto_validated'] ?? false,
    };
  }

  Future<bool> deleteProperty(int propertyId) async {
    try {
      final response = await ApiService.delete('/admin/properties/$propertyId');
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      throw Exception('Erreur lors de la suppression de la propriété: $e');
    }
  }

  Future<AdminReport> getReport(String type, {DateTime? startDate, DateTime? endDate}) async {
    try {
      final params = <String, dynamic>{};
      if (startDate != null) {
        params['start_date'] = startDate.toIso8601String();
      }
      if (endDate != null) {
        params['end_date'] = endDate.toIso8601String();
      }
      final response = await ApiService.get('/admin/reports/$type', params: params);
      return AdminReport.fromJson(response.data);
    } catch (e) {
      throw Exception('Erreur lors de la récupération du rapport: $e');
    }
  }

  Future<List<MonthlyGrowth>> getMonthlyGrowth(int months) async {
    try {
      final response = await ApiService.get('/admin/stats/growth', params: {'months': months.toString()});
      final data = response.data;
      if (data is List) {
        return data.map((json) => MonthlyGrowth.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Erreur lors de la récupération des données de croissance: $e');
    }
  }

  Future<List<PropertyInquiry>> getPropertyInquiries(int propertyId) async {
    try {
      final response = await ApiService.get('/admin/properties/$propertyId/inquiries');
      final data = response.data;
      if (data is List) {
        return data.map((json) => PropertyInquiry.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Erreur lors de la récupération des demandes: $e');
    }
  }

  Future<List<PropertyViewing>> getPropertyViewings(int propertyId) async {
    try {
      final response = await ApiService.get('/admin/properties/$propertyId/viewings');
      final data = response.data;
      if (data is List) {
        return data.map((json) => PropertyViewing.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Erreur lors de la récupération des visites: $e');
    }
  }

  // ========== WITHDRAWALS ==========

  Future<List<Map<String, dynamic>>> getWithdrawals({String? status, int perPage = 20}) async {
    try {
      final params = <String, dynamic>{'per_page': perPage.toString()};
      if (status != null) params['status'] = status;
      
      final response = await ApiService.get('/admin/withdrawals', params: params);
      final data = response.data;

      
      if (data is List) {
        return List<Map<String, dynamic>>.from(data);
      }
      if (data is Map && data['data'] is List) {
        return List<Map<String, dynamic>>.from(data['data']);
      }

      return [];
    } catch (e) {

      throw Exception('Erreur lors de la récupération des retraits: $e');
    }
  }

  Future<Map<String, dynamic>> approveWithdrawal(int withdrawalId) async {
    try {
      final response = await ApiService.post('/admin/withdrawals/$withdrawalId/approve', data: {});
      return response.data;
    } catch (e) {
      throw Exception('Erreur lors de l\'approbation du retrait: $e');
    }
  }

  Future<Map<String, dynamic>> rejectWithdrawal(int withdrawalId, {String? reason}) async {
    try {
      final response = await ApiService.post('/admin/withdrawals/$withdrawalId/reject', data: {
        if (reason != null) 'reason': reason,
      });
      return response.data;
    } catch (e) {
      throw Exception('Erreur lors du rejet du retrait: $e');
    }
  }

  // ========== REJECT METHODS ==========

// REMOVED rejectAgent - Auto-validation no reject
  Future<Map<String, dynamic>> rejectAgent(int agentId, {String? reason}) async => {'success': false};

  Future<Map<String, dynamic>> rejectOwner(int ownerId, {String? reason}) async {
    try {
      final response = await ApiService.post('/admin/owners/$ownerId/reject', data: {
        if (reason != null) 'reason': reason,
      });
      return response.data;
    } catch (e) {
      throw Exception('Erreur lors du rejet du propriétaire: $e');
    }
  }

  Future<Map<String, dynamic>> rejectProperty(int propertyId, {String? reason}) async {
    try {
      final response = await ApiService.post('/admin/properties/$propertyId/reject', data: {
        if (reason != null) 'reason': reason,
      });
      return response.data;
    } catch (e) {
      throw Exception('Erreur lors du rejet de la propriété: $e');
    }
  }

  Future<Map<String, dynamic>> getWithdrawalStats() async {
    try {
      final response = await ApiService.get('/admin/withdrawals/stats');
      return response.data;
    } catch (e) {
      throw Exception('Erreur lors de la récupération des stats de retraits: $e');
    }
  }

  // ========== ALL USERS ==========

  Future<Map<String, dynamic>> getAllUsers({String? status, String? type, int perPage = 20}) async {
    try {
      final params = <String, dynamic>{'per_page': perPage.toString()};
      if (status != null) params['status'] = status;
      if (type != null) params['type'] = type;
      
      final response = await ApiService.get('/admin/users', params: params);
      final data = response.data;
      
      List<User> users = [];
      Map<String, dynamic> stats = {};
      
      if (data is Map && data['success'] == true) {
        // Extraire les utilisateurs
        try {
          final usersData = data['data']['users']['data'] as List;
          users = usersData.map((json) => User.fromJson(json)).toList();
        } catch (e) {
          if (data['data'] is List) {
            users = (data['data'] as List).map((json) => User.fromJson(json)).toList();
          }
          if (data['data'] is Map && data['data']['users'] is List) {
            users = (data['data']['users'] as List).map((json) => User.fromJson(json)).toList();
          }
        }
        
        // Extraire les stats si disponibles
        if (data['stats'] != null) {
          stats = data['stats'] as Map<String, dynamic>;
        }
      }
      if (data is List) {
        users = data.map((json) => User.fromJson(json)).toList();
      }
      
      return {
        'users': users,
        'stats': stats,
        'total': users.length,
      };
    } catch (e) {
      throw Exception('Erreur lors de la récupération des utilisateurs: $e');
    }
  }

  Future<List<User>> getAllAgents({int perPage = 20}) async {
    try {
      // Utiliser l'endpoint spécifique pour les agents validés
      final response = await ApiService.get('/admin/agents', params: {'per_page': perPage.toString()});
      final data = response.data;

      
      if (data is Map && data['success'] == true) {
        try {
          // L'API retourne un format paginé: { "success": true, "data": { "current_page": 1, "data": [...], ... } }
          final agentsData = data['data']['data'] as List;
          return agentsData.map((json) => User.fromJson(json)).toList();
        } catch (e) {

          // Fallback: essayer data['data'] directement si c'est une liste
          if (data['data'] is List) {
            return (data['data'] as List).map((json) => User.fromJson(json)).toList();
          }
        }
      }
      if (data is List) {
        return data.map((json) => User.fromJson(json)).toList();
      }
      return [];
    } catch (e) {

      throw Exception('Erreur lors de la récupération des agents: $e');
    }
  }

  Future<List<User>> getAllOwners({int perPage = 20}) async {
    try {
      // Utiliser l'endpoint spécifique pour les propriétaires validés
      final response = await ApiService.get('/admin/owners', params: {'per_page': perPage.toString()});
      final data = response.data;
      if (data is Map && data['success'] == true) {
        try {
          final ownersData = data['data']['data'] as List;
          return ownersData.map((json) => User.fromJson(json)).toList();
        } catch (e) {
          if (data['data'] is List) {
            return (data['data'] as List).map((json) => User.fromJson(json)).toList();
          }
        }
      }
      if (data is List) {
        return data.map((json) => User.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Erreur lors de la récupération des propriétaires: $e');
    }
  }

  Future<Map<String, dynamic>> updateUserStatus(int userId, String status) async {
    try {
      final response = await ApiService.put('/admin/users/$userId/status', data: {'status': status});
      return response.data;
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du statut: $e');
    }
  }

  // ========== CREATE USERS ==========

  Future<Map<String, dynamic>> createOwner(Map<String, dynamic> ownerData) async {
    try {
      final response = await ApiService.post('/admin/owners', data: ownerData);
      return response.data;
    } catch (e) {
      throw Exception('Erreur lors de la création du propriétaire: $e');
    }
  }

  Future<Map<String, dynamic>> createAgent(Map<String, dynamic> agentData) async {
    try {
      final response = await ApiService.post('/admin/agents', data: agentData);
      return response.data;
    } catch (e) {
      throw Exception('Erreur lors de la création de l\'agent: $e');
    }
  }

  // ========== PROPERTY MANAGEMENT ==========

  Future<Property> getPropertyDetail(int propertyId) async {
    try {
      final response = await ApiService.get('/admin/properties/$propertyId');
      final data = response.data;
      
      if (data is Map && data['success'] == true && data['data'] != null) {
        return Property.fromJson(_convertApiJsonToPropertyJson(data['data']));
      }
      throw Exception('Format de réponse invalide');
    } catch (e) {
      throw Exception('Erreur lors de la récupération du détail de la propriété: $e');
    }
  }

  Future<List<Property>> getNewProperties() async {
    try {
      final response = await ApiService.get('/admin/properties/new');
      final data = response.data;
      
      if (data is Map && data['success'] == true && data['data'] != null) {
        final dataMap = _toStringMap(data['data']);
        if (dataMap['properties'] is List) {
          final propertiesData = dataMap['properties'] as List;
          return propertiesData
              .where((json) => json != null && json is Map)
              .map((json) => Property.fromJson(_convertApiJsonToPropertyJson(_toStringMap(json))))
              .toList();
        }
        if (dataMap['data'] is List) {
          return (dataMap['data'] as List)
              .where((json) => json != null && json is Map)
              .map((json) => Property.fromJson(_convertApiJsonToPropertyJson(_toStringMap(json))))
              .toList();
        }
      }
      return [];
    } catch (e) {
      throw Exception('Erreur lors de la récupération des nouvelles propriétés: $e');
    }
  }

  Future<List<Property>> getRejectedProperties() async {
    try {
      final response = await ApiService.get('/admin/properties/rejected');
      final data = response.data;
      
      if (data is Map && data['success'] == true && data['data'] != null) {
        final dataMap = _toStringMap(data['data']);
        if (dataMap['properties'] is List) {
          final propertiesData = dataMap['properties'] as List;
          return propertiesData
              .where((json) => json != null && json is Map)
              .map((json) => Property.fromJson(_convertApiJsonToPropertyJson(_toStringMap(json))))
              .toList();
        }
        if (dataMap['data'] is List) {
          return (dataMap['data'] as List)
              .where((json) => json != null && json is Map)
              .map((json) => Property.fromJson(_convertApiJsonToPropertyJson(_toStringMap(json))))
              .toList();
        }
      }
      return [];
    } catch (e) {
      throw Exception('Erreur lors de la récupération des propriétés rejetées: $e');
    }
  }

  // ========== NOTIFICATIONS ==========

  Future<List<Map<String, dynamic>>> getPropertyNotifications({int perPage = 20}) async {
    try {
      final response = await ApiService.get('/admin/properties/notifications', params: {'per_page': perPage.toString()});
      final data = response.data;
      
      if (data is Map && data['success'] == true && data['data'] != null) {
        if (data['data'] is List) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }
      if (data is List) {
        return List<Map<String, dynamic>>.from(data);
      }
      return [];
    } catch (e) {
      throw Exception('Erreur lors de la récupération des notifications: $e');
    }
  }

  // ========== ADMIN PROPERTY CREATION ==========

  /// Create property directly (no validation required)
  Future<Property> createProperty(Map<String, dynamic> data, {List<XFile>? photos}) async {
    try {
      final response = photos != null && photos.isNotEmpty
          ? await ApiService.uploadProperty('/admin/properties', data, photos)
          : await ApiService.post('/admin/properties', data: data);

      if (response.statusCode == 201) {
        final responseData = response.data;
        if (responseData['success']) {
          return Property.fromJson(responseData['data']);
        }
      }

      throw Exception('Erreur lors de la création du bien par l\'admin');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Get all properties without validation filter (for admin)
  Future<List<Property>> getAllPropertiesNoFilter({int page = 1}) async {
    try {
      final response = await ApiService.get('/admin/properties/all', params: {
        'page': page,
        'per_page': 20,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          try {
            final dataMap = data['data'] as Map<String, dynamic>;
            if (dataMap['data'] is List) {
              final propertiesList = dataMap['data'] as List;
              return propertiesList
                  .where((json) => json != null && json is Map<String, dynamic>)
                  .map((json) => Property.fromJson(_convertApiJsonToPropertyJson(json as Map<String, dynamic>)))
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
}
