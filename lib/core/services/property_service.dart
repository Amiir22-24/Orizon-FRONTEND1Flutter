// lib/core/services/property_service.dart
import 'dart:math' as math;
import 'api_service.dart';
import '../models/property.dart';
import 'package:dio/dio.dart';

class PropertyService {
  // Get all properties with filters
  Future<List<Property>> getProperties({
    String? catalogType,
    String? propertyType,
    String? operationType,
    String? city,
    double? minPrice,
    double? maxPrice,
    int? starRating,
    String? status,
    int page = 1,
    bool excludeOccupied = false,
  }) async {
    try {
      const endpoint = '/properties';
      
      final response = await ApiService.get(endpoint, params: {
        if (catalogType != null) 'catalog_type': catalogType,
        if (propertyType != null) 'property_type': propertyType,
        if (operationType != null) 'operation_type': operationType,
        if (city != null) 'city': city,
        if (minPrice != null) 'min_price': minPrice,
        if (maxPrice != null) 'max_price': maxPrice,
        if (starRating != null) 'star_rating': starRating,
        if (excludeOccupied) 'exclude_occupied': 'true',
        'page': page,
        'per_page': 15,
      });

      if (response.statusCode == 200) {
        final dynamic data = response.data;
        
        if (data is! Map<String, dynamic>) {
          if (data is List) {
            final properties = data
                .where((json) => json != null && json is Map<String, dynamic>)
                .map((json) => Property.fromJson(json as Map<String, dynamic>))
                .toList();
            return properties;
          }
          return [];
        }
        
        bool isSuccess = false;
        try {
          final successValue = data['success'];
          if (successValue is bool) {
            isSuccess = successValue;
          } else if (successValue is int) {
            isSuccess = successValue == 1;
          } else if (successValue is String) {
            isSuccess = successValue.toLowerCase() == 'true';
          } else if (successValue == null) {
            isSuccess = true;
          }
        } catch (e) {
          isSuccess = true;
        }

        if (isSuccess && data['data'] != null) {
          try {
            final dataData = data['data'];
            if (dataData is Map<String, dynamic> && dataData['data'] is List) {
              final dataList = dataData['data'] as List;
              return dataList
                  .where((json) => json != null && json is Map<String, dynamic>)
                  .map((json) => Property.fromJson(json as Map<String, dynamic>))
                  .toList();
            }
            if (dataData is List) {
              return dataData
                  .where((json) => json != null && json is Map<String, dynamic>)
                  .map((json) => Property.fromJson(json as Map<String, dynamic>))
                  .toList();
            }
          } catch (e) {}
        }
      }
      return [];
    } catch (e) {
      if (e is DioException) {}
      return [];
    }
  }

  // Mark property as occupied
  Future<bool> markPropertyAsOccupied({
    required int propertyId,
    required int userId,
    String? contractUrl,
  }) async {
    try {
      final response = await ApiService.post('/properties/$propertyId/occupy', data: {
        'user_id': userId,
        if (contractUrl != null) 'contract_url': contractUrl,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Get properties created by specific agent
  Future<List<Property>> getAgentProperties(int agentId, {int page = 1}) async {
    try {
      final response = await ApiService.get('/agent/$agentId/properties', params: {
        'page': page,
        'per_page': 20,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final dataMap = data['data'] as Map<String, dynamic>;
          if (dataMap['data'] is List) {
            final propertiesList = dataMap['data'] as List;
            return propertiesList
                .where((json) => json != null && json is Map<String, dynamic>)
                .map((json) => Property.fromJson(json as Map<String, dynamic>))
                .toList();
          }
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Upload occupation contract PDF
  Future<bool> uploadOccupationContract({
    required int propertyId,
    required String filePath,
  }) async {
    try {
      final formData = FormData.fromMap({
        'contract': await MultipartFile.fromFile(filePath, filename: 'contract.pdf'),
      });
      
      final response = await ApiService.post(
        '/properties/$propertyId/contract',
        data: formData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Get featured properties
  Future<List<Property>> getFeaturedProperties() async {
    try {
      final response = await ApiService.get('/properties/featured');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic>? dataList = data['data'] as List<dynamic>?;
          if (dataList != null) {
            return dataList
                .where((json) => json != null && json is Map<String, dynamic>)
                .map((json) => Property.fromJson(json as Map<String, dynamic>))
                .toList();
          }
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Get property by ID
  Future<Property?> getPropertyById(int id) async {
    try {
      final response = await ApiService.get('/properties/$id');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return Property.fromJson(data['data']);
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get favorites
  Future<List<Property>> getFavorites() async {
    try {
      final response = await ApiService.get('/favorites');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic>? dataList = data['data'] as List<dynamic>?;
          if (dataList != null) {
            return dataList
                .where((json) => json != null && json is Map<String, dynamic>)
                .map((json) => Property.fromJson(json as Map<String, dynamic>))
                .toList();
          }
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Add to favorites
  Future<bool> addToFavorites(int propertyId) async {
    try {
      final response = await ApiService.post('/favorites', data: {
        'property_id': propertyId,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Remove from favorites
  Future<bool> removeFromFavorites(int favoriteId) async {
    try {
      final response = await ApiService.delete('/favorites/$favoriteId');

      if (response.statusCode == 200) {
        final data = response.data;
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Create inquiry
  Future<bool> createInquiry(int propertyId, String message) async {
    try {
      final response = await ApiService.post('/inquiries', data: {
        'property_id': propertyId,
        'message': message,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Create property
  Future<Property> createProperty(Map<String, dynamic> data) async {
    try {
      final calculatedStars = calculateStarsFromPropertyData(data);
      data['star_rating'] = calculatedStars;
      data['status'] = 'validated';

      final response = await ApiService.post('/properties', data: data);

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
  Future<Property> updateProperty(int id, Map<String, dynamic> data) async {
    try {
      final response = await ApiService.put('/properties/$id', data: data);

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
  Future<bool> deleteProperty(int id) async {
    try {
      final response = await ApiService.delete('/properties/$id');

      if (response.statusCode == 200) {
        final data = response.data;
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Search properties
  Future<List<Property>> searchProperties(String query) async {
    try {
      final response = await ApiService.get('/properties/search', params: {
        'q': query,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic>? dataList = data['data'] as List<dynamic>?;
          if (dataList != null) {
            return dataList
                .where((json) => json != null && json is Map<String, dynamic>)
                .map((json) => Property.fromJson(json as Map<String, dynamic>))
                .toList();
          }
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Get nearby properties
  Future<List<Property>> getNearbyProperties(double lat, double lng) async {
    try {
      final response = await ApiService.get('/properties/nearby', params: {
        'latitude': lat,
        'longitude': lng,
        'radius': 5,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic>? dataList = data['data'] as List<dynamic>?;
          if (dataList != null) {
            return dataList
                .where((json) => json != null && json is Map<String, dynamic>)
                .map((json) => Property.fromJson(json as Map<String, dynamic>))
                .toList();
          }
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // ========== AUTOMATIC STAR RATING SYSTEM ==========

  static int calculateStarRating({
    required String propertyType,
    required List<String> amenities,
    required int bedrooms,
    required int bathrooms,
    required double? surfaceArea,
  }) {
    int score = 0;

    switch (propertyType.toLowerCase()) {
      case 'villa':
        score += 20;
        break;
      case 'appartment':
      case 'apartment':
      case 'maison':
        score += 15;
        break;
      case 'duplex':
        score += 12;
        break;
      case 'studio':
      case 'loft':
        score += 8;
        break;
      case 'bureau':
      case 'local_commercial':
        score += 5;
        break;
      default:
        score += 10;
    }

    List<String> premiumAmenities = [
      'piscine', 'garage', 'climatisation', 'furnished', 'security',
      'elevator', 'internet', 'balcon', 'terrasse', 'jardin', 'guard',
      'cuisine_equipee', 'water_included', 'electricity_included', 'parking',
    ];

    for (String amenity in amenities) {
      String normalizedAmenity = amenity.toLowerCase().replaceAll(' ', '_');
      if (premiumAmenities.contains(normalizedAmenity)) {
        score += 5;
      } else {
        score += 2;
      }
    }

    score += (bedrooms > 0 ? bedrooms : 0) * 5;
    score += (bathrooms > 0 ? bathrooms : 0) * 3;

    if (surfaceArea != null) {
      if (surfaceArea >= 200) score += 15;
      else if (surfaceArea >= 100) score += 10;
      else if (surfaceArea >= 50) score += 5;
      else if (surfaceArea > 0) score += 3;
    }

    if (score >= 100) return 5;
    else if (score >= 75) return 4;
    else if (score >= 50) return 3;
    else if (score >= 25) return 2;
    else return 1;
  }

  static int calculateStarsFromPropertyData(Map<String, dynamic> propertyData) {
    return calculateStarRating(
      propertyType: propertyData['property_type'] ?? 'apartment',
      amenities: List<String>.from(propertyData['amenities'] ?? []),
      bedrooms: int.tryParse(propertyData['bedrooms']?.toString() ?? '0') ?? 0,
      bathrooms: int.tryParse(propertyData['bathrooms']?.toString() ?? '0') ?? 0,
      surfaceArea: double.tryParse(propertyData['surface_area']?.toString() ?? '0'),
    );
  }

  // ========== NEARBY SEARCH UTILITIES ==========

  /// Calculate distance between two coordinates using Haversine formula
  static double calculateDistanceKm({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    const double earthRadius = 6371; // km
    
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    
    final a = (math.sin(dLat / 2) * math.sin(dLat / 2)) +
              (math.cos(_toRadians(lat1)) * math.cos(_toRadians(lat2)) *
               math.sin(dLon / 2) * math.sin(dLon / 2));
    
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    
    return earthRadius * c;
  }

  static double _toRadians(double degree) {
    return degree * math.pi / 180;
  }

  /// Filter properties by distance from a center point
  static List<Property> filterByDistance({
    required List<Property> properties,
    required double centerLat,
    required double centerLon,
    double radiusKm = 5.0,
  }) {
    return properties.where((property) {
      final distance = calculateDistanceKm(
        lat1: centerLat,
        lon1: centerLon,
        lat2: property.latitude,
        lon2: property.longitude,
      );
      return distance <= radiusKm;
    }).toList()
      ..sort((a, b) {
        final distA = calculateDistanceKm(lat1: centerLat, lon1: centerLon, lat2: a.latitude, lon2: a.longitude);
        final distB = calculateDistanceKm(lat1: centerLat, lon1: centerLon, lat2: b.latitude, lon2: b.longitude);
        return distA.compareTo(distB);
      });
  }

  /// Get properties near a location with custom radius
  Future<List<Property>> getPropertiesNearby({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
    int page = 1,
  }) async {
    try {
      final response = await ApiService.get('/properties/nearby', params: {
        'latitude': latitude,
        'longitude': longitude,
        'radius': radiusKm.round(),
        'page': page,
        'per_page': 20,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic>? dataList = data['data'] is List 
            ? data['data'] 
            : data['data']['data'] as List<dynamic>?;
          
          if (dataList != null) {
            return dataList
                .where((json) => json != null && json is Map<String, dynamic>)
                .map((json) => Property.fromJson(json as Map<String, dynamic>))
                .toList();
          }
        }
      }

      // Fallback: get all available properties and filter locally
      final allProperties = await getProperties(excludeOccupied: true, page: page);
      return filterByDistance(
        properties: allProperties,
        centerLat: latitude,
        centerLon: longitude,
        radiusKm: radiusKm,
      );
    } catch (e) {
      try {
        final allProperties = await getProperties(excludeOccupied: true);
        return filterByDistance(
          properties: allProperties,
          centerLat: latitude,
          centerLon: longitude,
          radiusKm: radiusKm,
        );
      } catch (e2) {
        return [];
      }
    }
  }

  /// Search properties by location name (city, region, address)
  Future<List<Property>> searchByLocation(String locationQuery) async {
    try {
      final response = await ApiService.get('/properties/search', params: {
        'q': locationQuery,
        'type': 'location',
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic>? dataList = data['data'] is List
              ? data['data']
              : data['data']['data'] as List<dynamic>?;
          
          if (dataList != null) {
            return dataList
                .where((json) => json != null && json is Map<String, dynamic>)
                .map((json) => Property.fromJson(json as Map<String, dynamic>))
                .toList();
          }
        }
      }

      // Fallback: search in all properties
      final allProperties = await getProperties();
      final query = locationQuery.toLowerCase();
      return allProperties.where((property) {
        return property.city.toLowerCase().contains(query) ||
               property.region.toLowerCase().contains(query) ||
               property.address.toLowerCase().contains(query) ||
               (property.neighborhood?.toLowerCase().contains(query) ?? false);
      }).toList();
    } catch (e) {
      return [];
    }
  }
}
