// lib/core/providers/favorite_provider.dart
import 'package:flutter/material.dart';
import '../models/property.dart';
import '../services/storage_service.dart';

class FavoriteProvider with ChangeNotifier {
  final Set<int> _favoriteIds = {};
  final StorageService _storageService = StorageService();

  FavoriteProvider() {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final ids = await _storageService.getFavorites();
    _favoriteIds.clear();
    _favoriteIds.addAll(ids);
    notifyListeners();
  }

  Set<int> get favoriteIds => _favoriteIds;

  bool isFavorite(int propertyId) {
    return _favoriteIds.contains(propertyId);
  }

  void toggleFavorite(int propertyId) {
    if (_favoriteIds.contains(propertyId)) {
      _favoriteIds.remove(propertyId);
    } else {
      _favoriteIds.add(propertyId);
    }
    _storageService.saveFavorites(_favoriteIds.toList());
    notifyListeners();
  }

  void setFavorites(List<Property> properties) {
    _favoriteIds.clear();
    _favoriteIds.addAll(properties.map((p) => p.id));
    _storageService.saveFavorites(_favoriteIds.toList());
    notifyListeners();
  }

  void addFavorite(int propertyId) {
    _favoriteIds.add(propertyId);
    _storageService.saveFavorites(_favoriteIds.toList());
    notifyListeners();
  }

  void removeFavorite(int propertyId) {
    _favoriteIds.remove(propertyId);
    _storageService.saveFavorites(_favoriteIds.toList());
    notifyListeners();
  }
}

