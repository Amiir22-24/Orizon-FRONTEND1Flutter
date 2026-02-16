import 'dart:math' as math;
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Service pour gérer la géolocalisation et les opérations Google Maps
class GoogleMapsService {
  
  /// Vérifier et demander les permissions de localisation
  static Future<bool> checkAndRequestLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return false;
    }
    
    return true;
  }

  /// Obtenir la position actuelle de l'utilisateur
  static Future<Position?> getCurrentPosition() async {
    try {
      final hasPermission = await checkAndRequestLocationPermission();
      if (!hasPermission) return null;
      
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print('Erreur lors de la récupération de la position: $e');
      return null;
    }
  }

  /// Obtenir la position actuelle avec timeout
  static Future<Position?> getCurrentPositionWithTimeout({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      final hasPermission = await checkAndRequestLocationPermission();
      if (!hasPermission) return null;
      
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(timeout);
    } catch (e) {
      print('Erreur timeout position: $e');
      return null;
    }
  }

  /// Transformer une adresse en coordonnées (géocodage)
  static Future<List<Location>> getCoordinatesFromAddress(String address) async {
    try {
      return await locationFromAddress(address);
    } catch (e) {
      print('Erreur géocodage: $e');
      return [];
    }
  }

  /// Transformer des coordonnées en adresse (géocodage inverse)
  static Future<List<Placemark>> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      return await placemarkFromCoordinates(latitude, longitude);
    } catch (e) {
      print('Erreur géocodage inverse: $e');
      return [];
    }
  }

  /// Obtenir l'adresse formatée depuis des coordonnées
  static Future<String?> getFormattedAddress(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) return null;
      
      final placemark = placemarks.first;
      return _formatPlacemark(placemark);
    } catch (e) {
      print('Erreur formatage adresse: $e');
      return null;
    }
  }

  /// Rechercher des lieux avec autocomplétion
  static Future<List<String>> searchPlaces(String query) async {
    if (query.length < 3) return [];
    
    try {
      final locations = await locationFromAddress(query);
      
      if (locations.isEmpty) return [];
      
      final addresses = <String>[];
      final maxResults = math.min(locations.length, 5);
      for (int i = 0; i < maxResults; i++) {
        final placemarks = await placemarkFromCoordinates(
          locations[i].latitude,
          locations[i].longitude,
        );
        if (placemarks.isNotEmpty) {
          addresses.add(_formatPlacemark(placemarks.first));
        }
      }
      
      return addresses;
    } catch (e) {
      print('Erreur recherche lieux: $e');
      return [];
    }
  }

  /// Formater un Placemark en adresse lisible
  static String _formatPlacemark(Placemark placemark) {
    final parts = <String>[];
    
    if (placemark.street != null && placemark.street!.isNotEmpty) {
      parts.add(placemark.street!);
    }
    if (placemark.subLocality != null && placemark.subLocality!.isNotEmpty) {
      parts.add(placemark.subLocality!);
    }
    if (placemark.locality != null && placemark.locality!.isNotEmpty) {
      parts.add(placemark.locality!);
    }
    if (placemark.administrativeArea != null && placemark.administrativeArea!.isNotEmpty) {
      parts.add(placemark.administrativeArea!);
    }
    if (placemark.country != null && placemark.country!.isNotEmpty) {
      parts.add(placemark.country!);
    }
    
    return parts.join(', ');
  }

  /// Calculer la distance entre deux points en kilomètres
  static double calculateDistance({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000;
  }

  /// Vérifier si un point est dans un rayon donné
  static bool isWithinRadius({
    required double centerLat,
    required double centerLon,
    required double pointLat,
    required double pointLon,
    required double radiusKm,
  }) {
    final distance = calculateDistance(
      lat1: centerLat,
      lon1: centerLon,
      lat2: pointLat,
      lon2: pointLon,
    );
    return distance <= radiusKm;
  }

  /// Obtenir des coordonnées par défaut pour le Togo
  static Position getDefaultPosition() {
    return Position(
      latitude: 6.1725,
      longitude: 1.2314,
      timestamp: DateTime.now(),
      accuracy: 0,
      altitude: 0,
      heading: 0,
      speed: 0,
      speedAccuracy: 0,
      altitudeAccuracy: 0,
      headingAccuracy: 0,
    );
  }

  /// Suggestions de lieux pour le Togo
  static List<String> getTogoPlaceSuggestions() {
    return [
      'Lomé, Togo',
      'Kara, Togo',
      'Sokodé, Togo',
      'Kpalimé, Togo',
      'Atakpamé, Togo',
      'Dapaong, Togo',
      'Niamtougou, Togo',
      'Aného, Togo',
      'Tsevie, Togo',
      'Mango, Togo',
    ];
  }
}

