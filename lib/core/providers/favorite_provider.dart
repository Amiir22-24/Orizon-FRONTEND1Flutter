// lib/core/providers/favorite_provider.dart
import 'package:flutter/material.dart';
import '../models/property.dart';

class FavoriteProvider with ChangeNotifier {
  final Set<int> _favoriteIds = {};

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
    notifyListeners();
  }

  void setFavorites(List<Property> properties) {
    _favoriteIds.clear();
    _favoriteIds.addAll(properties.map((p) => p.id));
    notifyListeners();
  }

  void addFavorite(int propertyId) {
    _favoriteIds.add(propertyId);
    notifyListeners();
  }

  void removeFavorite(int propertyId) {
    _favoriteIds.remove(propertyId);
    notifyListeners();
  }
}

