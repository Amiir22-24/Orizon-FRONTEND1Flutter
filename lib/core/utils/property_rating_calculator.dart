import 'dart:math' as math;

/// Calculateur automatique de notation pour les propriétés
/// Calcule une note de 1 à 5 étoiles basée sur les caractéristiques de la propriété
/// 
/// Ce fichier contient uniquement la logique de calcul (sans dépendances Flutter)
/// Pour l'affichage UI, utiliser property_rating_display.dart
class PropertyRatingCalculator {
  
  /// Équipements premium qui ajoutent plus de points
  static const List<String> _premiumAmenities = [
    'piscine',
    'jardin',
    'climatisation',
    'garage',
    'elevator',
    'furnished',
  ];
  
  /// Équipements de base
  static const List<String> _basicAmenities = [
    'cuisine_equipee',
    'balcon',
    'water_included',
    'electricity_included',
    'internet',
  ];
  
  /// Équipements standards
  static const List<String> _standardAmenities = [
    'garage',
    'parking',
    'security',
    'guard',
    'terrasse',
  ];

  /// Calcule la note étoiles (1-5) pour une propriété
  /// 
  /// Paramètres:
  /// - [amenities]: Liste des équipements de la propriété
  /// - [condition]: État de la propriété (new, good, average, to_renovate)
  /// - [surfaceArea]: Surface en mètres carrés
  /// - [bedrooms]: Nombre de chambres
  /// - [city]: Ville de la propriété
  /// 
  /// Retourne: Un entier entre 1 et 5
  static int calculateRating({
    required List<String> amenities,
    required String condition,
    required int surfaceArea,
    required int bedrooms,
    String? city,
  }) {
    int score = 0;

    // 1. Score selon l'état de la propriété (max 25 points)
    score += _getConditionScore(condition);

    // 2. Score selon le nombre de chambres (max 15 points)
    score += _getBedroomsScore(bedrooms);

    // 3. Score selon la surface (max 15 points)
    score += _getSurfaceScore(surfaceArea);

    // 4. Score selon les équipements (max 35 points)
    score += _getAmenitiesScore(amenities);

    // 5. Bonus de localisation (max 10 points)
    score += _getLocationScore(city);

    // Conversion du score total en étoiles (max 100 points -> 5 étoiles)
    return _convertScoreToStars(score);
  }

  /// Calcule le score basé sur l'état de la propriété
  static int _getConditionScore(String condition) {
    switch (condition.toLowerCase()) {
      case 'new':
        return 25;
      case 'good':
        return 20;
      case 'average':
        return 12;
      case 'to_renovate':
      case 'renovation_needed':
        return 5;
      default:
        return 10;
    }
  }

  /// Calcule le score basé sur le nombre de chambres
  static int _getBedroomsScore(int bedrooms) {
    if (bedrooms >= 5) return 15;
    if (bedrooms >= 4) return 13;
    if (bedrooms >= 3) return 10;
    if (bedrooms >= 2) return 7;
    if (bedrooms >= 1) return 4;
    return 1;
  }

  /// Calcule le score basé sur la surface
  static int _getSurfaceScore(int surfaceArea) {
    if (surfaceArea >= 300) return 15;
    if (surfaceArea >= 200) return 12;
    if (surfaceArea >= 150) return 10;
    if (surfaceArea >= 100) return 7;
    if (surfaceArea >= 50) return 4;
    if (surfaceArea > 0) return 2;
    return 0;
  }

  /// Calcule le score basé sur les équipements
  static int _getAmenitiesScore(List<String> amenities) {
    int score = 0;
    final amenitiesLower = amenities.map((a) => a.toLowerCase()).toList();

    // Équipements premium: 5 points chacun
    for (final amenity in _premiumAmenities) {
      if (amenitiesLower.contains(amenity)) {
        score += 5;
      }
    }

    // Équipements de base: 3 points chacun
    for (final amenity in _basicAmenities) {
      if (amenitiesLower.contains(amenity)) {
        score += 3;
      }
    }

    // Équipements standards: 2 points chacun
    for (final amenity in _standardAmenities) {
      if (amenitiesLower.contains(amenity)) {
        score += 2;
      }
    }

    // Bonus de diversité: 3 points si plus de 5 équipements
    if (amenities.length > 5) {
      score += 3;
    }

    // Bonus de complémentarité: 5 points si mix équipements
    final hasPremium = _premiumAmenities.any((a) => amenitiesLower.contains(a));
    final hasBasic = _basicAmenities.any((a) => amenitiesLower.contains(a));
    if (hasPremium && hasBasic) {
      score += 5;
    }

    return score.clamp(0, 35);
  }

  /// Calcule le score de localisation
  static int _getLocationScore(String? city) {
    if (city == null || city.isEmpty) return 0;

    // Villes principales (au Togo: Lomé, Kara, Sokodé, etc.)
    final majorCities = ['lomé', 'lome', 'kara', 'sokodé', 'sokode', 'kpalimé', 'kpalime'];
    final regionalCapitals = ['atakpamé', 'atakpame', 'dapaong', 'dapao', 'niamtougou'];

    final cityLower = city.toLowerCase();

    if (majorCities.any((c) => cityLower.contains(c))) {
      return 10;
    }
    if (regionalCapitals.any((c) => cityLower.contains(c))) {
      return 7;
    }
    return 4;
  }

  /// Convertit le score total en note étoiles (1-5)
  static int _convertScoreToStars(int score) {
    // Score max théorique: 25 + 15 + 15 + 35 + 10 = 100
    
    if (score >= 80) return 5;
    if (score >= 65) return 4;
    if (score >= 45) return 3;
    if (score >= 25) return 2;
    return 1;
  }

  /// Retourne la description textuelle de la note
  static String getRatingDescription(int rating) {
    switch (rating) {
      case 5:
        return 'Excellent - Équipements premium';
      case 4:
        return 'Très bien - Bon confort';
      case 3:
        return 'Correct - Équipements standards';
      case 2:
        return 'Basique - Équipements minimum';
      default:
        return 'Simple - Équipements essentiels';
    }
  }

  /// Retourne la couleur associée à la note (code couleur hexadécimal)
  static int getRatingColor(int rating) {
    switch (rating) {
      case 5:
        return 0xFF2E7D32; // Vert foncé
      case 4:
        return 0xFF4CAF50; // Vert
      case 3:
        return 0xFFFFA726; // Orange
      case 2:
        return 0xFFFF9800; // Orange foncé
      default:
        return 0xFFE53935; // Rouge
    }
  }

  /// Génère la liste des étoiles visuelles
  /// Retourne une liste de booléens [true, true, true, false, false] pour 3 étoiles
  static List<bool> getStarsList(int rating) {
    return List.generate(5, (index) => index < rating);
  }

  /// Calcule la note et retourne un objet complet
  static PropertyRating calculateFullRating({
    required List<String> amenities,
    required String condition,
    required int surfaceArea,
    required int bedrooms,
    String? city,
  }) {
    final rating = calculateRating(
      amenities: amenities,
      condition: condition,
      surfaceArea: surfaceArea,
      bedrooms: bedrooms,
      city: city,
    );

    return PropertyRating(
      stars: rating,
      description: getRatingDescription(rating),
      score: _calculateRawScore(
        amenities: amenities,
        condition: condition,
        surfaceArea: surfaceArea,
        bedrooms: bedrooms,
        city: city,
      ),
      maxScore: 100,
    );
  }

  /// Calcule le score brut (pour debug/affichage)
  static int _calculateRawScore({
    required List<String> amenities,
    required String condition,
    required int surfaceArea,
    required int bedrooms,
    String? city,
  }) {
    return _getConditionScore(condition) +
        _getBedroomsScore(bedrooms) +
        _getSurfaceScore(surfaceArea) +
        _getAmenitiesScore(amenities) +
        _getLocationScore(city);
  }
}

/// Classe représentant la note complète d'une propriété
class PropertyRating {
  final int stars;
  final String description;
  final int score;
  final int maxScore;

  const PropertyRating({
    required this.stars,
    required this.description,
    required this.score,
    required this.maxScore,
  });

  /// Pourcentage de la note (0-100)
  double get percentage => (score / maxScore) * 100;

  /// Liste des étoiles
  List<bool> get starsList => PropertyRatingCalculator.getStarsList(stars);

  /// Couleur de la note
  int get color => PropertyRatingCalculator.getRatingColor(stars);

  /// Formate le score pour l'affichage
  String get formattedScore => '$score/$maxScore';

  Map<String, dynamic> toJson() {
    return {
      'stars': stars,
      'description': description,
      'score': score,
      'maxScore': maxScore,
      'percentage': percentage,
    };
  }

  factory PropertyRating.fromJson(Map<String, dynamic> json) {
    return PropertyRating(
      stars: json['stars'] as int,
      description: json['description'] as String,
      score: json['score'] as int,
      maxScore: json['maxScore'] as int,
    );
  }
}

