import 'api_service.dart';
import '../models/property.dart';
import '../models/contract.dart';
import 'package:image_picker/image_picker.dart';

class OwnerService {
  // Get owner dashboard
  Future<Map<String, dynamic>> getDashboard() async {
    try {
      final response = await ApiService.get('/owner/dashboard');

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

// Get owner's properties
  Future<List<Property>> getProperties({String? status, int page = 1}) async {
    try {
      final response = await ApiService.get('/owner/properties', params: {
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
    
    // Parser owner (pour owner, le owner est l'utilisateur lui-même)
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
          ? await ApiService.uploadProperty('/owner/properties', data, photos)
          : await ApiService.post('/owner/properties', data: data);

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
      final response = await ApiService.put('/owner/properties/$propertyId', data: data);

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

  // Get contracts
  Future<List<Contract>> getContracts({String? status, int page = 1}) async {
    try {
      final response = await ApiService.get('/owner/contracts', params: {
        if (status != null) 'status': status,
        'page': page,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return (data['data'] as List)
              .map((json) => Contract.fromJson(json))
              .toList();
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // Get payments
  Future<List<Map<String, dynamic>>> getPayments({String? status, int page = 1}) async {
    try {
      final response = await ApiService.get('/owner/payments', params: {
        if (status != null) 'status': status,
        'page': page,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // Get withdrawals
  Future<List<Map<String, dynamic>>> getWithdrawals({String? status, int page = 1}) async {
    try {
      final response = await ApiService.get('/owner/withdrawals', params: {
        if (status != null) 'status': status,
        'page': page,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // Create withdrawal request
  Future<Map<String, dynamic>> createWithdrawal(double amount, String method) async {
    try {
      final response = await ApiService.post('/owner/withdrawals', data: {
        'amount': amount,
        'method': method,
      });

      if (response.statusCode == 201) {
        final data = response.data;
        return {
          'success': data['success'] ?? false,
          'message': data['message'],
          'data': data['data'],
        };
      }

      return {'success': false, 'message': 'Erreur lors de la demande de retrait'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Get balance
  Future<double> getBalance() async {
    try {
      final response = await ApiService.get('/owner/balance');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return data['data']['balance']?.toDouble() ?? 0.0;
        }
      }

      return 0.0;
    } catch (e) {
      return 0.0;
    }
  }
}
