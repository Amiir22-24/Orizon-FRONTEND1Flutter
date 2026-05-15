// lib/core/providers/property_provider.dart
import 'package:flutter/material.dart';
import '../models/property.dart';
import '../services/property_service.dart';

class PropertyProvider with ChangeNotifier {
  final PropertyService _propertyService = PropertyService();

  List<Property> _properties = [];
  List<Property> _featuredProperties = [];
  List<Property> _favorites = [];
  Property? _selectedProperty;
  bool _isLoading = false;
  String? _errorMessage;
  bool _hasMore = true;
  int _currentPage = 1;

  List<Property> get properties => _properties;
  List<Property> get featuredProperties => _featuredProperties;
  List<Property> get favorites => _favorites;
  Property? get selectedProperty => _selectedProperty;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;

  // Filters
  String? _catalogType;
  String? _propertyType;
  String? _operationType;
  String? _city;
  double? _minPrice;
  double? _maxPrice;
  int? _starRating;

  void setFilters({
    String? catalogType,
    String? propertyType,
    String? operationType,
    String? city,
    double? minPrice,
    double? maxPrice,
    int? starRating,
  }) {
    _catalogType = catalogType;
    _propertyType = propertyType;
    _operationType = operationType;
    _city = city;
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    _starRating = starRating;
    _currentPage = 1;
    _properties = [];
    fetchProperties();
  }

  void clearFilters() {
    _catalogType = null;
    _propertyType = null;
    _operationType = null;
    _city = null;
    _minPrice = null;
    _maxPrice = null;
    _starRating = null;
    _currentPage = 1;
    _properties = [];
    fetchProperties();
  }

  Future<void> fetchProperties({bool loadMore = false}) async {
    if (_isLoading || (!loadMore && !_hasMore)) return;

    _isLoading = true;
    if (!loadMore) {
      _errorMessage = null;
    }
    notifyListeners();

    try {
      final newProperties = await _propertyService.getProperties(
        catalogType: _catalogType,
        propertyType: _propertyType,
        operationType: _operationType,
        city: _city,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        starRating: _starRating,
        // Le status est géré par l'endpoint /properties/validated dans le service
        page: _currentPage,
      );

      if (loadMore) {
        _properties.addAll(newProperties);
      } else {
        _properties = newProperties;
      }

      _hasMore = newProperties.length == 15;
      if (_hasMore) {
        _currentPage++;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchFeaturedProperties() async {
    try {
      _featuredProperties = await _propertyService.getFeaturedProperties();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> fetchPropertyById(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedProperty = await _propertyService.getPropertyById(id);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetches a property by ID without updating the provider's global state.
  /// Useful for list items.
  Future<Property?> getPropertyById(int id) async {
    return await _propertyService.getPropertyById(id);
  }

  Future<void> fetchFavorites() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _favorites = await _propertyService.getFavorites();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addToFavorites(int propertyId) async {
    try {
      final success = await _propertyService.addToFavorites(propertyId);
      if (success) {
        await fetchFavorites();
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeFromFavorites(int favoriteId) async {
    try {
      final success = await _propertyService.removeFromFavorites(favoriteId);
      if (success) {
        _favorites.removeWhere((p) => p.id == favoriteId);
        notifyListeners();
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  bool isFavorite(int propertyId) {
    return _favorites.any((p) => p.id == propertyId);
  }

  Future<bool> createInquiry(int propertyId, String message) async {
    try {
      return await _propertyService.createInquiry(propertyId, message);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> createProperty(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final property = await _propertyService.createProperty(data);
      _properties.insert(0, property);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

