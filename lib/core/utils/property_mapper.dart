// lib/core/utils/property_mapper.dart

/// Mapper pour convertir les valeurs du frontend vers le format attendu par le backend
/// Permet d'uniformiser les données envoyées à l'API
class PropertyMapper {
  
  // ========== MAPPINGS ==========

  /// Mapping pour la condition de la propriété
  /// Frontend → Backend
  static const Map<String, String> _conditionMapping = {
    'renovation_needed': 'to_renovate',
    'old': 'to_renovate',
    'needs_work': 'to_renovate',
    'average': 'average',
    'good': 'good',
    'new': 'new',
  };

  /// Mapping pour la période de prix
  /// Frontend → Backend
  static const Map<String, String> _pricePeriodMapping = {
    'yearly': 'annual',
    'monthly': 'monthly',
    'daily': 'daily',
  };

  /// Mapping pour les types de propriété (Français → Anglais)
  static const Map<String, String> _propertyTypeMapping = {
    'appartement': 'apartment',
    'maison': 'house',
    'villa': 'villa',
    'studio': 'studio',
    'duplex': 'duplex',
    'loft': 'loft',
    'bureau': 'office',
    'boutique': 'shop',
    'entrepôt': 'warehouse',
    'entrepot': 'warehouse',
    'local_commercial': 'commercial_space',
    'immeuble': 'building',
    'terrain': 'land',
    'terrain_constructible': 'buildable_land',
    'terrain_agricole': 'agricultural_land',
  };

  // ========== METHODS ==========

  /// Convertit la condition du frontend vers le backend
  static String mapCondition(String frontendValue) {
    final normalized = frontendValue.toLowerCase().trim();
    return _conditionMapping[normalized] ?? frontendValue;
  }

  /// Convertit la période de prix du frontend vers le backend
  static String mapPricePeriod(String frontendValue) {
    final normalized = frontendValue.toLowerCase().trim();
    return _pricePeriodMapping[normalized] ?? frontendValue;
  }

  /// Convertit le type de propriété du frontend vers le backend
  static String mapPropertyType(String frontendValue) {
    final normalized = frontendValue.toLowerCase().trim();
    return _propertyTypeMapping[normalized] ?? frontendValue;
  }

  /// Convertit les équipements (nettoyage et normalisation)
  static List<String> mapAmenities(List<String> amenities) {
    return amenities
        .map((e) => e.trim().toLowerCase().replaceAll(' ', '_'))
        .where((e) => e.isNotEmpty)
        .toList();
  }

  /// Nettoie et normalise une chaîne
  static String cleanString(String value) {
    return value.trim();
  }

  /// Convertit un numéro de téléphone au format international
  static String formatPhoneNumber(String phone) {
    // Enlever tous les caractères non numériques
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    
    // Ajouter le préfixe +228 si nécessaire
    if (digits.length == 8 && !digits.startsWith('228')) {
      return '+228$digits';
    } else if (digits.length == 10 && digits.startsWith('228')) {
      return '+$digits';
    }
    
    return phone;
  }

  /// Formate un prix en nombre (enlève les espaces et symboles)
  static double? parsePrice(String priceStr) {
    // Enlever les espaces, virgules et symboles
    final cleaned = priceStr
        .replaceAll(RegExp(r'[^\d.]'), '')
        .replaceAll(',', '.');
    
    return double.tryParse(cleaned);
  }

  /// Formate une surface (enlève les unités et espaces)
  static double? parseSurface(String surfaceStr) {
    final cleaned = surfaceStr
        .replaceAll(RegExp(r'[^\d.]'), '')
        .replaceAll(',', '.');
    
    return double.tryParse(cleaned);
  }

  /// Convertit les coordonnées GPS
  static double? parseCoordinate(String coordStr) {
    final cleaned = coordStr.replaceAll(',', '.');
    return double.tryParse(cleaned);
  }

  /// Applique tous les mappings à la fois sur les données d'une propriété
  static Map<String, dynamic> mapPropertyData(Map<String, dynamic> data) {
    final mapped = Map<String, dynamic>.from(data);

    // Mapper la condition
    if (mapped['condition'] != null) {
      mapped['condition'] = mapCondition(mapped['condition']);
    }

    // Mapper la période de prix
    if (mapped['price_period'] != null) {
      mapped['price_period'] = mapPricePeriod(mapped['price_period']);
    }

    // Mapper le type de propriété
    if (mapped['property_type'] != null) {
      mapped['property_type'] = mapPropertyType(mapped['property_type']);
    }

    // Mapper les équipements
    if (mapped['amenities'] != null && mapped['amenities'] is List) {
      mapped['amenities'] = mapAmenities(List<String>.from(mapped['amenities']));
    }

    // Nettoyer les chaînes
    final stringFields = ['title', 'description', 'address', 'city', 'region', 'neighborhood'];
    for (final field in stringFields) {
      if (mapped[field] != null) {
        mapped[field] = cleanString(mapped[field].toString());
      }
    }

    // Parser les nombres
    if (mapped['price'] != null) {
      final price = parsePrice(mapped['price'].toString());
      if (price != null) mapped['price'] = price;
    }

    if (mapped['surface_area'] != null) {
      final surface = parseSurface(mapped['surface_area'].toString());
      if (surface != null) mapped['surface_area'] = surface;
    }

    if (mapped['latitude'] != null) {
      final lat = parseCoordinate(mapped['latitude'].toString());
      if (lat != null) mapped['latitude'] = lat;
    }

    if (mapped['longitude'] != null) {
      final lng = parseCoordinate(mapped['longitude'].toString());
      if (lng != null) mapped['longitude'] = lng;
    }

    // Parser les entiers
    final intFields = ['bedrooms', 'bathrooms', 'floors', 'star_rating'];
    for (final field in intFields) {
      if (mapped[field] != null) {
        mapped[field] = int.tryParse(mapped[field].toString()) ?? mapped[field];
      }
    }

    return mapped;
  }

  // ========== REVERSE MAPPINGS (Backend → Frontend) ==========

  /// Convertit la condition du backend vers le frontend (pour affichage)
  static String mapConditionToFrontend(String backendValue) {
    // Pour l'instant, on retourne tel quel car le frontend utilise les mêmes valeurs
    return backendValue;
  }

  /// Convertit la période de prix du backend vers le frontend (pour affichage)
  static String mapPricePeriodToFrontend(String backendValue) {
    // Pour l'instant, on retourne tel quel
    return backendValue;
  }

  /// Convertit le type de propriété du backend vers le frontend (pour affichage)
  static String mapPropertyTypeToFrontend(String backendValue) {
    // Inverser le mapping
    for (final entry in _propertyTypeMapping.entries) {
      if (entry.value == backendValue.toLowerCase()) {
        return entry.key;
      }
    }
    return backendValue;
  }
}

