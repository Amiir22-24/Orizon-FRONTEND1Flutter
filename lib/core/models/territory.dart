import 'package:flutter/material.dart';

/// Modèle Territory pour les zones géographiques assignées aux agents
class Territory {
  final int id;
  final String name;
  final String city;
  final String region;
  final String? neighborhood;
  final String? description;
  final int propertyCount;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Territory({
    required this.id,
    this.name = '',
    this.city = '',
    this.region = '',
    this.neighborhood,
    this.description,
    this.propertyCount = 0,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory Territory.fromJson(Map<String, dynamic> json) {
    return Territory(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      city: json['city'] ?? '',
      region: json['region'] ?? '',
      neighborhood: json['neighborhood'],
      description: json['description'],
      propertyCount: json['property_count'] ?? 0,
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'city': city,
      'region': region,
      'neighborhood': neighborhood,
      'description': description,
      'property_count': propertyCount,
      'is_active': isActive,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  String get displayName {
    if (neighborhood != null && neighborhood!.isNotEmpty) {
      return '$name ($neighborhood, $city)';
    }
    return '$name, $city';
  }

  Color get statusColor => isActive ? Colors.green : Colors.grey;
}

/// Modèle pour les données de territoire lors de la création/modification
class TerritoryFormData {
  String name;
  String city;
  String region;
  String? neighborhood;
  String? description;
  bool isActive;

  TerritoryFormData({
    this.name = '',
    this.city = '',
    this.region = '',
    this.neighborhood,
    this.description,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'city': city,
      'region': region,
      if (neighborhood != null) 'neighborhood': neighborhood,
      if (description != null) 'description': description,
      'is_active': isActive,
    };
  }

  bool get isValid {
    return name.isNotEmpty && city.isNotEmpty && region.isNotEmpty;
  }
}

/// Liste des régions du Togo pour les territoires
class TogoRegions {
  static const List<String> all = [
    'Maritime',
    'Plateaux',
    'Centrale',
    'Kara',
    'Savanes',
  ];

  static List<String> getCitiesForRegion(String region) {
    switch (region) {
      case 'Maritime':
        return ['Lomé', 'Aného', 'Tabligbo', 'Vogan', 'Notsè', 'Kpalimé'];
      case 'Plateaux':
        return ['Atakpamé', 'Kpalimé', 'Badou', 'Notsè', 'Aképé'];
      case 'Centrale':
        return ['Sokodé', 'Bassar', ' Tchamba', 'Sotouboua'];
      case 'Kara':
        return ['Kara', 'Kara', 'Niamtougou', 'Bouna'];
      case 'Savanes':
        return ['Dapaong', 'Cinkassé', 'Mandouri', 'Kouma-Konda'];
      default:
        return [];
    }
  }
}

