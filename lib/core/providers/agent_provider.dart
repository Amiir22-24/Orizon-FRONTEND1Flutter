// lib/core/providers/agent_provider.dart
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../models/property.dart';
import '../models/commission.dart';
import '../models/territory.dart';
import '../models/agent_performance.dart';
import '../models/user.dart';
import '../services/agent_service.dart';
import 'package:image_picker/image_picker.dart';
import '../services/profile_service.dart';

class AgentProvider with ChangeNotifier {
  final AgentService _agentService = AgentService();

  List<Property> _agentProperties = [];
  Map<String, dynamic> _dashboard = {};
  List<Commission> _commissions = [];
  CommissionSummary? _commissionSummary;
  List<Territory> _territories = [];
  AgentPerformance? _performance;
  bool _isLoading = false;
  String? _errorMessage;

List<Property> get agentProperties => _agentProperties;
  Map<String, dynamic> get dashboard => _dashboard;
  List<Commission> get commissions => _commissions;
  CommissionSummary? get commissionSummary => _commissionSummary;
  List<Territory> get territories => _territories;
  AgentPerformance? get performance => _performance;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Count properties by status
  int get totalProperties => _agentProperties.length;
  
  // AVANT: Les propriétés avaient besoin de validation
  // int get pendingProperties => _agentProperties.where((p) => p.status == 'pending').length;
  // int get validatedProperties => _agentProperties.where((p) => p.status == 'validated').length;
  // int get rejectedProperties => _agentProperties.where((p) => p.status == 'rejected').length;
  // int get draftProperties => _agentProperties.where((p) => p.status == 'draft').length;
  
  // APRÈS: Validation automatique - plus de statut 'pending'
  // Toutes les propriétés sont auto-approuvées (status = 'approved')
  int get availableProperties => _agentProperties.where((p) => p.isAvailable && !p.isOccupied).length;
  
  int get occupiedProperties => _agentProperties.where((p) => p.isOccupied).length;
  
  // Pour compatibilité - compte les propriétés par statut original
  int get approvedProperties => _agentProperties.where((p) => p.status == 'approved' || p.status == 'validated').length;
  
  int get rejectedProperties => _agentProperties.where((p) => p.status == 'rejected').length;

  Future<void> fetchDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _dashboard = await _agentService.getDashboard();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAgentProperties({String? status, int page = 1}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _agentProperties = await _agentService.getProperties(status: status, page: page);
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
      final property = await _agentService.createProperty(data, photos: photos);
      _agentProperties.add(property);
      _isLoading = false;
      notifyListeners();
      return property;
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 422) {
        final data = e.response?.data;
        if (data is Map && data.containsKey('errors')) {
          final errors = data['errors'] as Map;
          final firstError = errors.values.first;
          _errorMessage = firstError is List ? firstError.first : firstError.toString();
        } else {
          _errorMessage = data['message'] ?? 'Erreur de validation (422)';
        }
      } else {
        _errorMessage = e.toString();
      }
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
      final updatedProperty = await _agentService.updateProperty(propertyId, data);
      final index = _agentProperties.indexWhere((p) => p.id == propertyId);
      if (index != -1) {
        _agentProperties[index] = updatedProperty;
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

  Future<bool> deleteProperty(int propertyId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _agentService.deleteProperty(propertyId);
      if (success) {
        _agentProperties.removeWhere((p) => p.id == propertyId);
      }
      _isLoading = false;
      notifyListeners();
      return success;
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

  // ===== COMMISSIONS =====

  Future<void> fetchCommissions({String? status, int page = 1}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _agentService.getCommissions(status: status, page: page);
      _commissions = result['commissions'] ?? [];
      _commissionSummary = result['summary'] != null 
          ? CommissionSummary.fromJson(result['summary']) 
          : null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ===== TERRITORIES =====

  Future<void> fetchTerritories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _territories = await _agentService.getTerritories();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addTerritory(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _agentService.addTerritory(data);
      if (result['success'] == true) {
        final newTerritory = Territory.fromJson(result['data']);
        _territories.add(newTerritory);
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _errorMessage = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTerritory(int territoryId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _agentService.deleteTerritory(territoryId);
      if (success) {
        _territories.removeWhere((t) => t.id == territoryId);
      }
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ===== PERFORMANCE =====

  Future<void> fetchPerformance({String? period}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _agentService.getPerformanceReport(period: period);
      _performance = AgentPerformance.fromJson(data);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ===== CALCULATE SCORE =====

  Map<String, dynamic> calculatePropertyScore(Map<String, dynamic> propertyData) {
    return _agentService.calculatePropertyScore(propertyData);
  }

  // ===== OWNER REGISTRATION =====

  /// Check if an owner already exists by phone or email
  Future<User?> checkExistingOwner({String? phone, String? email}) async {
    try {
      return await _agentService.checkExistingOwner(phone: phone, email: email);
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    }
  }

  /// Register a new owner or return existing one
  /// Returns the created User with their matricule, or null if existing owner found
  Future<User?> registerOwner(Map<String, dynamic> ownerData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final owner = await _agentService.registerOwner(ownerData);
      if (owner != null) {
        _isLoading = false;
        notifyListeners();
        return owner;
      }
      _errorMessage = 'Erreur lors de l\'enregistrement du propriétaire';
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 422) {
        final data = e.response?.data;
        if (data is Map && data.containsKey('errors')) {
          final errors = data['errors'] as Map;
          _errorMessage = errors.values.first.toString();
        } else {
          _errorMessage = data['message'] ?? 'Erreur de validation (422)';
        }
      } else {
        _errorMessage = e.toString();
      }
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Get list of owners registered by this agent
  /// Update agent profile
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final profileService = ProfileService();
      final result = await profileService.updateAgentProfile(
        commissionRate: data['commission_rate'],
        phone: data['phone'],
        validationStatus: data['validation_status'],
        validationNotes: data['validation_notes'],
      );
      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      throw e;
    }
  }

  /// Fetch current agent profile details
  Future<void> fetchProfile() async {
    _isLoading = true;
    notifyListeners();

    try {
      final profileService = ProfileService();
      final profileData = await profileService.fetchAgentProfile();
      // Update local state if needed
    } catch (e) {
      _errorMessage = 'Impossible de charger le profil: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<User>> fetchRegisteredOwners() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final owners = await _agentService.getRegisteredOwners();
      _isLoading = false;
      notifyListeners();
      return owners;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return [];
    }
  }
}
