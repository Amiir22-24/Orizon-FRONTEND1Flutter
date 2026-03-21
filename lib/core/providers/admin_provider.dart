// lib/core/providers/admin_provider.dart
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/property.dart';
import '../models/transaction.dart';
import '../services/admin_service.dart';
import '../services/transaction_service.dart';

class AdminProvider with ChangeNotifier {
  final AdminService _adminService = AdminService();
  final TransactionService _transactionService = TransactionService();

  bool _isCreatingAgent = false;

  Map<String, dynamic> _dashboard = {};
  // NOTE: Après l'auto-validation des propriétés (Janvier 2025),
  // les propriétés n'ont plus besoin de validation Admin
  // On garde cette liste vide ou pour d'autres validations futures si nécessaire
  List<dynamic> _pendingValidations = [];
  List<User> _pendingAgents = [];
  List<User> _pendingOwners = [];
  List<Property> _allProperties = [];
  List<User> _allUsers = [];
  List<User> _allAgents = [];
  List<User> _allOwners = [];
  List<User> _allSimpleUsers = [];
  
  // Transaction management
  List<Transaction> _allTransactions = [];
  List<Transaction> _pendingTransactions = [];
  TransactionStats? _transactionStats;
  
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, dynamic> get dashboard => _dashboard;
  List<dynamic> get pendingValidations => _pendingValidations;
  List<User> get pendingAgents => _pendingAgents;
  List<User> get pendingOwners => _pendingOwners;
  List<Property> get allProperties => _allProperties;
  List<User> get allUsers => _allUsers;
  List<User> get allAgents => _allAgents;
  List<User> get allOwners => _allOwners;
  List<User> get allSimpleUsers => _allSimpleUsers;
  List<Transaction> get allTransactions => _allTransactions;
  List<Transaction> get pendingTransactions => _pendingTransactions;
  TransactionStats? get transactionStats => _transactionStats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rawDashboard = await _adminService.getDashboard();

      
      // Transformer les données de l'API dans le format attendu par l'interface
      // L'API retourne: { "data": { "users": { ... }, "properties": { ... }, "pending_validations": { ... } } }
      final data = rawDashboard['data'] as Map<String, dynamic>? ?? {};
      
      // Extraire les valeurs imbriquées manuellement
      final usersData = data['users'] as Map<String, dynamic>? ?? {};
      final propertiesData = data['properties'] as Map<String, dynamic>? ?? {};
      final pendingData = data['pending_validations'] as Map<String, dynamic>? ?? {};
      
      _dashboard = {
        'total_users': _getNestedInt(usersData, 'total'),
        'total_agents': _getNestedInt(usersData, 'agents'),
        'total_owners': _getNestedInt(usersData, 'owners'),
        'total_properties': _getNestedInt(propertiesData, 'total'),
        'pending_agents': _getNestedInt(pendingData, 'agents'),
        'pending_owners': _getNestedInt(pendingData, 'owners'),
        'pending_properties': _getNestedInt(pendingData, 'properties'),
        // Garder les données brutes aussi
        'raw_data': rawDashboard,
      };
      

    } catch (e) {

      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  int _getNestedInt(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  Future<void> fetchPendingValidations() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // L'API retourne agents et owners dans la même réponse
      final validations = await _adminService.getPendingValidations();
      
      print('DEBUG fetchPendingValidations - validations keys: ${validations.keys.toList()}');
      
      // Extraire les propriétés (toujours une liste)
      _pendingValidations = (validations['properties'] as List?) ?? [];

      
      // Extraire les agents et les convertir en User
      final agentsFromApi = (validations['agents'] as List?) ?? [];
      _pendingAgents = agentsFromApi.map((json) {

        return User.fromJson(json);
      }).toList();

      
      // Extraire les propriétaires et les convertir en User
      final ownersFromApi = (validations['owners'] as List?) ?? [];
      _pendingOwners = ownersFromApi.map((json) {

        return User.fromJson(json);
      }).toList();

      
    } catch (e) {

      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPendingAgents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _pendingAgents = await _adminService.getPendingAgents();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPendingOwners() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _pendingOwners = await _adminService.getPendingOwners();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool get isCreatingAgent => _isCreatingAgent;

  Future<bool> createAgent(Map<String, dynamic> agentData) async {
    _isCreatingAgent = true;
    notifyListeners();

    try {
      final result = await _adminService.createAgent(agentData);
      return result['success'] ?? false;
    } finally {
      _isCreatingAgent = false;
      notifyListeners();
    }
  }

  Future<bool> validateAgent(int agentId) async {
    try {
      final result = await _adminService.validateAgent(agentId);
      if (result['success'] ?? false) {
        // Remove from pending list
        _pendingAgents.removeWhere((agent) => agent.id == agentId);
        notifyListeners();
      }
      return result['success'] ?? false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> validateOwner(int ownerId) async {
    try {
      final result = await _adminService.validateOwner(ownerId);
      if (result['success'] ?? false) {
        // Remove from pending list
        _pendingOwners.removeWhere((owner) => owner.id == ownerId);
        notifyListeners();
      }
      return result['success'] ?? false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> validateProperty(int propertyId, int stars) async {
    try {
      final result = await _adminService.validateProperty(propertyId, stars);
      if (result['success'] ?? false) {
        // Remove from pending list
        _pendingValidations.removeWhere((property) => property['id'] == propertyId);
        notifyListeners();
      }
      return result['success'] ?? false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectAgent(int agentId, {String? notes}) async {
    try {
      final result = await _adminService.validateAgent(agentId, action: 'reject', notes: notes);
      if (result['success'] ?? false) {
        // Remove from pending list
        _pendingAgents.removeWhere((agent) => agent.id == agentId);
        notifyListeners();
      }
      return result['success'] ?? false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectOwner(int ownerId, {String? notes}) async {
    try {
      final result = await _adminService.validateOwner(ownerId, action: 'reject', notes: notes);
      if (result['success'] ?? false) {
        // Remove from pending list
        _pendingOwners.removeWhere((owner) => owner.id == ownerId);
        notifyListeners();
      }
      return result['success'] ?? false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectProperty(int propertyId, {String? reason}) async {
    try {
      final result = await _adminService.rejectProperty(propertyId, reason: reason);
      if (result['success'] ?? false) {
        // Remove from pending list
        _pendingValidations.removeWhere((property) => property['id'] == propertyId);
        notifyListeners();
      }
      return result['success'] ?? false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchAllProperties({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allProperties = await _adminService.getAllProperties(status: status);
      // Trier les propriétés du plus récent au plus ancien
      _allProperties.sort((a, b) => (b.createdAt ?? DateTime.now()).compareTo(a.createdAt ?? DateTime.now()));
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteProperty(int propertyId) async {
    try {
      final result = await _adminService.deleteProperty(propertyId);
      if (result) {
        // Remove from all properties list
        _allProperties.removeWhere((property) => property.id == propertyId);
        notifyListeners();
      }
      return result;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ========== FETCH ALL USERS ==========

  Future<void> fetchAllUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Charger tous les utilisateurs validés (agents + propriétaires)
      _allUsers = await _adminService.getAllUsers(status: 'validated');
      
      // También cargar agentes y propietarios específicos para las pestañas
      await Future.wait([
        fetchAllAgents(),
        fetchAllOwners(),
      ]);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllAgents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allAgents = await _adminService.getAllAgents();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllOwners() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allOwners = await _adminService.getAllOwners();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllSimpleUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Extraire les utilisateurs simples depuis les données du dashboard
      final simpleUsersFromDashboard = _extractSimpleUsersFromDashboard();

      if (simpleUsersFromDashboard.isNotEmpty) {
        _allSimpleUsers = simpleUsersFromDashboard;
        print('DEBUG fetchAllSimpleUsers: ${_allSimpleUsers.length} utilisateurs chargés (depuis dashboard)');
      } else {
        // Fallback: essayer l'endpoint API
        _allSimpleUsers = await _adminService.getAllSimpleUsers();
        print('DEBUG fetchAllSimpleUsers: ${_allSimpleUsers.length} utilisateurs chargés (depuis API)');
      }
    } catch (e) {

      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<User> _extractSimpleUsersFromDashboard() {
    // Extraire les utilisateurs simples (user_type = "user") depuis les données du dashboard
    final List<User> simpleUsers = [];

    try {
      final rawData = _dashboard['raw_data'];
      if (rawData is Map<String, dynamic>) {
        final data = rawData['data'] as Map<String, dynamic>? ?? {};
        final recentActivities = data['recent_activities'] as Map<String, dynamic>? ?? {};
        final users = recentActivities['users'] as List? ?? [];

        for (var userJson in users) {
          if (userJson is Map<String, dynamic>) {
            final userType = userJson['user_type'] as String?;
            if (userType == 'user') {
              simpleUsers.add(User.fromJson(userJson));
            }
          }
        }


      }
    } catch (e) {

    }

    return simpleUsers;
  }

  Future<bool> updateUserStatus(int userId, String status) async {
    try {
      final result = await _adminService.updateUserStatus(userId, status);
      if (result['success'] ?? false) {
        // Refresh all users lists
        fetchAllUsers();
        fetchAllAgents();
        fetchAllOwners();
        notifyListeners();
      }
      return result['success'] ?? false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ========== TRANSACTION MANAGEMENT ==========

  Future<void> fetchAllTransactions({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allTransactions = await _transactionService.getAllTransactions(status: status);

    } catch (e) {

      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPendingTransactions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _pendingTransactions = await _transactionService.getPendingTransactions();

    } catch (e) {

      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTransactionStats() async {
    try {
      _transactionStats = await _transactionService.getTransactionStats();

    } catch (e) {

    }
  }

  Future<bool> verifyTransaction(int transactionId, {String? notes}) async {
    try {
      final result = await _transactionService.verifyTransaction(transactionId, notes: notes);
      if (result['success'] == true) {
        // Remove from pending list
        _pendingTransactions.removeWhere((tx) => tx.id == transactionId);
        // Refresh all transactions
        await fetchAllTransactions();
        notifyListeners();
      }
      return result['success'] == true;
    } catch (e) {

      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectTransaction(int transactionId, {required String reason}) async {
    try {
      final result = await _transactionService.rejectTransaction(transactionId, reason: reason);
      if (result['success'] == true) {
        // Remove from pending list
        _pendingTransactions.removeWhere((tx) => tx.id == transactionId);
        notifyListeners();
      }
      return result['success'] == true;
    } catch (e) {

      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<List<Transaction>> getTransactionsByUser(int userId) async {
    try {
      return await _transactionService.getTransactionsByUser(userId);
    } catch (e) {

      return [];
    }
  }

  Future<List<Transaction>> getUserToOwnerTransactions({String? status}) async {
    try {
      return await _transactionService.getUserToOwnerTransactions(status: status);
    } catch (e) {

      return [];
    }
  }
}
