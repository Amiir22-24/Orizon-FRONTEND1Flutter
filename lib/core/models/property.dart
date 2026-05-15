// lib/core/models/property.dart
import 'package:intl/intl.dart';
import '../utils/property_rating_calculator.dart';

// Helper function to safely convert various types to double
double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) {
    final parsed = double.tryParse(value);
    return parsed ?? 0.0;
  }
  return 0.0;
}

// Helper function to safely convert various types to int
int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) {
    final parsed = int.tryParse(value.split('.')[0]); // Remove decimal part if string
    return parsed ?? 0;
  }
  return 0;
}

// Helper function to parse main photo URL from photos list
String _parseMainPhotoUrl(Map<String, dynamic> json) {
  // First try direct field
  if (json['main_photo_url'] != null && json['main_photo_url'] is String) {
    return json['main_photo_url'] as String;
  }
  
  // Then try to parse from photos list
  try {
    final photosList = json['photos'] as List?;
    if (photosList != null && photosList.isNotEmpty) {
      final firstPhoto = photosList.first;
      
      // Handle direct String URL (New Backend format)
      if (firstPhoto is String) {
        return firstPhoto;
      }
      
      // Handle Map structure (Old/Alternative format)
      if (firstPhoto is Map<String, dynamic>) {
        final mainPhoto = photosList.firstWhere(
          (p) => p != null && p is Map<String, dynamic> && p['is_main'] == true,
          orElse: () => firstPhoto,
        );
        return mainPhoto['photo_url'] as String? ?? mainPhoto['url'] as String? ?? '';
      }
    }
  } catch (e) {
    // Ignore parsing errors
  }
  
  return '';
}

// Helper function to parse photos list
List<String> _parsePhotos(Map<String, dynamic> json) {
  try {
    final photosList = json['photos'] as List?;
    if (photosList != null) {
      return photosList
          .map((p) {
            if (p is String) return p;
            if (p is Map<String, dynamic>) {
              return p['photo_url'] as String? ?? p['url'] as String? ?? '';
            }
            return '';
          })
          .where((url) => url.isNotEmpty)
          .toList();
    }
  } catch (e) {
    // Ignore parsing errors
  }
  
  // Fallback to direct list if it's already a list of strings
  try {
    return List<String>.from(json['photos'] ?? []);
  } catch (e) {
    return [];
  }
}

class Property {
  final int id;
  final String title;
  final String description;
  final String catalogType; // residential, commercial, project
  final String propertyType; // apartment, house, villa, studio, bureau, etc.
  final String operationType; // rent, sale, lease, reservation
  final double price;
  final String currency;
  final String? pricePeriod; // monthly, yearly, daily
  final String condition; // new, good, average, renovation_needed
  final String address;
  final String city;
  final String region;
  final String? neighborhood;
  final double latitude;
  final double longitude;
  final int? bedrooms;
  final int? bathrooms;
  final double? surfaceArea; // in m²
  final int? floors;
  final int starRating;
  final String mainPhotoUrl;
  final List<String> photos;
  final List<String> amenities;
  final int ownerId;
  final String? ownerName;
  final String? ownerFirstName;
  final String? ownerLastName;
  final String? ownerPhone;
  final String? ownerMatricule; // Matricule du propriétaire
  final int? agentId; // Agent who created/managed this property
  final String? agentName;
  final bool isAvailable;
  final bool isFeatured;
  final String status; // pending, approved, rejected, etc.
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Auto-validation fields
  final double? qualityScore;
  final String? qualityLabel;
  final bool wasAutoValidated;
  
  // Occupation fields
  final bool isOccupied;
  final int? occupiedByUserId;
  final String? occupiedByUserName;
  final DateTime? occupiedAt;
  final String? contractUrl;

  Property({
    required this.id,
    required this.title,
    required this.description,
    required this.catalogType,
    required this.propertyType,
    required this.operationType,
    required this.price,
    required this.currency,
    this.pricePeriod,
    required this.condition,
    required this.address,
    required this.city,
    required this.region,
    this.neighborhood,
    required this.latitude,
    required this.longitude,
    this.bedrooms,
    this.bathrooms,
    this.surfaceArea,
    this.floors,
    required this.starRating,
    required this.mainPhotoUrl,
    required this.photos,
    required this.amenities,
    required this.ownerId,
    this.ownerName,
    this.ownerFirstName,
    this.ownerLastName,
    this.ownerPhone,
    this.ownerMatricule,
    this.agentId,
    this.agentName,
    this.isAvailable = true,
    this.isFeatured = false,
    this.status = 'approved',
    this.createdAt,
    this.updatedAt,
    this.qualityScore,
    this.qualityLabel,
    this.wasAutoValidated = false,
    this.isOccupied = false,
    this.occupiedByUserId,
    this.occupiedByUserName,
    this.occupiedAt,
    this.contractUrl,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: _toInt(json['id']),
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      catalogType: json['catalog_type'] ?? 'residential',
      propertyType: json['property_type'] ?? 'apartment',
      operationType: json['operation_type'] ?? 'rent',
      price: _toDouble(json['price']),
      currency: json['currency'] ?? 'XOF',
      pricePeriod: json['price_period'],
      condition: json['condition'] ?? 'good',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      region: json['region'] ?? '',
      neighborhood: json['neighborhood'],
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      bedrooms: json['bedrooms'] != null ? _toInt(json['bedrooms']) : null,
      bathrooms: json['bathrooms'] != null ? _toInt(json['bathrooms']) : null,
      surfaceArea: json['surface_area'] != null ? _toDouble(json['surface_area']) : null,
      floors: json['floors'] != null ? _toInt(json['floors']) : null,
      starRating: _toInt(json['star_rating']),
      mainPhotoUrl: _parseMainPhotoUrl(json),
      photos: _parsePhotos(json),
      amenities: List<String>.from(json['amenities'] ?? []),
      ownerId: _toInt(json['owner_id'] ?? (json['owner'] != null ? json['owner']['id'] : 0)),
      ownerName: json['owner_name'] ?? (json['owner'] != null ? '${json['owner']['first_name'] ?? ''} ${json['owner']['last_name'] ?? ''}'.trim() : null),
      ownerFirstName: json['owner_first_name'] ?? (json['owner'] != null ? json['owner']['first_name'] : null),
      ownerLastName: json['owner_last_name'] ?? (json['owner'] != null ? json['owner']['last_name'] : null),
      ownerPhone: json['owner_phone'] ?? (json['owner'] != null ? json['owner']['phone'] : null),
      ownerMatricule: json['owner_matricule'] ?? (json['owner'] != null ? json['owner']['matricule'] : null),
      agentId: json['agent_id'] != null 
          ? _toInt(json['agent_id']) 
          : (json['agent'] != null ? _toInt(json['agent']['id']) : null),
      agentName: json['agent_name'],
      isAvailable: json['is_available'] ?? true,
      isFeatured: json['is_featured'] ?? false,
      status: json['status'] ?? 'approved',
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.tryParse(json['updated_at']) 
          : null,
      // Auto-validation fields
      qualityScore: json['quality_score'] != null ? _toDouble(json['quality_score']) : null,
      qualityLabel: json['quality_label'],
      wasAutoValidated: json['was_auto_validated'] ?? false,
      // Occupation fields
      isOccupied: json['is_occupied'] ?? false,
      occupiedByUserId: json['occupied_by_user_id'] != null ? _toInt(json['occupied_by_user_id']) : null,
      occupiedByUserName: json['occupied_by_user_name'],
      occupiedAt: json['occupied_at'] != null ? DateTime.tryParse(json['occupied_at']) : null,
      contractUrl: json['contract_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'catalog_type': catalogType,
      'property_type': propertyType,
      'operation_type': operationType,
      'price': price,
      'currency': currency,
      'price_period': pricePeriod,
      'condition': condition,
      'address': address,
      'city': city,
      'region': region,
      'neighborhood': neighborhood,
      'latitude': latitude,
      'longitude': longitude,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'surface_area': surfaceArea,
      'floors': floors,
      'star_rating': starRating,
      'main_photo_url': mainPhotoUrl,
      'photos': photos,
      'amenities': amenities,
      'owner_id': ownerId,
      'owner_name': ownerName,
      'owner_phone': ownerPhone,
      'owner_matricule': ownerMatricule,
      'agent_id': agentId,
      'agent_name': agentName,
      'is_available': isAvailable,
      'is_featured': isFeatured,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      // Auto-validation fields
      'quality_score': qualityScore,
      'quality_label': qualityLabel,
      'was_auto_validated': wasAutoValidated,
      // Occupation fields
      'is_occupied': isOccupied,
      'occupied_by_user_id': occupiedByUserId,
      'occupied_by_user_name': occupiedByUserName,
      'occupied_at': occupiedAt?.toIso8601String(),
      'contract_url': contractUrl,
    };
  }

  String get formattedPrice {
    final format = NumberFormat('#,##0', 'fr_FR');
    return '${format.format(price)} $currency';
  }

  String get typeDisplay {
    switch (propertyType) {
      case 'apartment':
        return 'Appartement';
      case 'house':
        return 'Maison';
      case 'villa':
        return 'Villa';
      case 'studio':
        return 'Studio';
      case 'bureau':
        return 'Bureau';
      case 'magasin':
        return 'Magasin';
      case 'terrain':
        return 'Terrain';
      default:
        return 'Bien';
    }
  }

  String get operationDisplay {
    switch (operationType) {
      case 'sale':
        return 'À vendre';
      case 'rent':
        return 'À louer';
      case 'lease':
        return 'À céder';
      case 'reservation':
        return 'Réservation';
      default:
        return operationType;
    }
  }

  bool get isForRent => operationType == 'rent';
  bool get isForSale => operationType == 'sale';

  // Occupation status getter for compatibility
  String get occupationStatus => isOccupied ? 'occupied' : 'available';

  // Auto-calculated rating getter
  int get calculatedRating {
    if (starRating > 0) return starRating;
    return PropertyRatingCalculator.calculateRating(
      amenities: amenities,
      condition: condition,
      surfaceArea: surfaceArea?.toInt() ?? 0,
      bedrooms: bedrooms ?? 0,
      city: city,
    );
  }
}
