// lib/core/providers/owner_provider.dart
import 'package:flutter/material.dart';
import '../models/property.dart';
import '../services/owner_service.dart';
import 'package:image_picker/image_picker.dart';

class OwnerProvider with ChangeNotifier {
  final OwnerService _ownerService = OwnerService();

  List<Property> _ownerProperties = [];
  Map<String, dynamic> _dashboard = {};
  bool _isLoading = false;
  String? _errorMessage;

  List<Property> get ownerProperties => _ownerProperties;
  Map<String, dynamic> get dashboard => _dashboard;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Count properties by occupancy status
  int get totalProperties => _ownerProperties.length;
  
  int get availableProperties => _ownerProperties.where((p) => p.isAvailable && !p.isOccupied).length;
  
  int get occupiedProperties => _ownerProperties.where((p) => p.isOccupied).length;

  Future<void> fetchDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _dashboard = await _ownerService.getDashboard();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchOwnerProperties({String? status, int page = 1}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _ownerProperties = await _ownerService.getProperties(status: status, page: page);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Property?> createProperty(Map<String, dynamic> data, {List<XFile>? photos}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final property = await _ownerService.createProperty(data, photos: photos);
      _ownerProperties.add(property);
      _isLoading = false;
      notifyListeners();
      return property;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateProperty(int propertyId, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedProperty = await _ownerService.updateProperty(propertyId, data);
      final index = _ownerProperties.indexWhere((p) => p.id == propertyId);
      if (index != -1) {
        _ownerProperties[index] = updatedProperty;
      }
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
