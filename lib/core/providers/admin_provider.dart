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

  Map<String, dynamic> _dashboard = {};
  List<dynamic> _pendingValidations = [];
  List<User> _pendingAgents = [];
  List<User> _pendingOwners = [];
  List<Property> _allProperties = [];
  List<User> _allUsers = [];
  List<User> _allAgents = [];
  List<User> _allOwners = [];
  List<Map<String, dynamic>> _withdrawals = [];
  
  // Transaction management
  List<Transaction> _allTransactions = [];
  List<Transaction> _pendingTransactions = [];
  TransactionStats? _transactionStats;
  
  bool _isLoading = false;
  bool _isDashboardLoading = false;
  bool _isUsersLoading = false;
  bool _isPropertiesLoading = false;
  bool _isTransactionsLoading = false;
  String? _errorMessage;

  Map<String, dynamic> get dashboard => _dashboard;
  List<dynamic> get pendingValidations => _pendingValidations;
  List<User> get pendingAgents => _pendingAgents;
  List<User> get pendingOwners => _pendingOwners;
  List<Property> get allProperties => _allProperties;
  List<User> get allUsers => _allUsers;
  List<User> get allAgents => _allAgents;
  List<User> get allOwners => _allOwners;
  List<Map<String, dynamic>> get withdrawals => _withdrawals;
  List<Transaction> get allTransactions => _allTransactions;
  List<Transaction> get pendingTransactions => _pendingTransactions;
  TransactionStats? get transactionStats => _transactionStats;
  bool get isLoading => _isLoading || _isDashboardLoading || _isUsersLoading || _isPropertiesLoading || _isTransactionsLoading;
  bool get isDashboardLoading => _isDashboardLoading;
  bool get isUsersLoading => _isUsersLoading;
  bool get isPropertiesLoading => _isPropertiesLoading;
  bool get isTransactionsLoading => _isTransactionsLoading;
  String? get errorMessage => _errorMessage;

  // ========== DASHBOARD ==========

  Future<void> fetchDashboard() async {
    _isDashboardLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rawDashboard = await _adminService.getDashboard();

      if (rawDashboard['success'] == true && rawDashboard['data'] != null) {
        final data = rawDashboard['data'] as Map<String, dynamic>;
        
        _dashboard = {
          'total_users': _safeInt(data['total_users']) ?? 0,
          'total_agents': _safeInt(data['total_agents']) ?? 0,
          'total_owners': _safeInt(data['total_owners']) ?? 0,
          'total_properties': _safeInt(data['total_properties']) ?? 0,
          'total_validated_properties': _safeInt(data['total_validated_properties']) ?? 0,
          'total_pending_properties': _safeInt(data['total_pending_properties']) ?? 0,
          'total_rejected_properties': _safeInt(data['total_rejected_properties']) ?? 0,
          'total_auto_validated': _safeInt(data['total_auto_validated']) ?? 0,
          'total_inactive_users': _safeInt(data['total_inactive_users']) ?? 0,
          'total_pending_requests': _safeInt(data['total_pending_requests']) ?? 0,
          'average_property_rating': _safeDouble(data['average_property_rating']) ?? 0.0,
          'properties_by_quality': data['properties_by_quality'] ?? {},
          'raw_data': rawDashboard,
        };
      } else {
        _dashboard = {};
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isDashboardLoading = false;
      notifyListeners();
    }
  }

  // Safe parsing helpers
  int? _safeInt(dynamic val) {
    if (val == null) return null;
    if (val is int) return val;
    if (val is String) return int.tryParse(val);
    if (val is num) return val.toInt();
    return null;
  }

  double? _safeDouble(dynamic val) {
    if (val == null) return null;
    if (val is double) return val;
    if (val is String) return double.tryParse(val);
    if (val is num) return val.toDouble();
    return null;
  }

  // ========== PENDING VALIDATIONS ==========

  Future<void> fetchPendingValidations() async {
    _isPropertiesLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _adminService.getPendingValidations();
      _pendingValidations = result['validations'] ?? [];
    } catch (e) {
      _errorMessage = e.toString();
      _pendingValidations = [];
    } finally {
      _isPropertiesLoading = false;
      notifyListeners();
    }
  }

  // ========== PENDING AGENTS & OWNERS ==========

  Future<void> fetchPendingAgents() async {
    _isUsersLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _pendingAgents = await _adminService.getPendingAgents();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isUsersLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPendingOwners() async {
    _isUsersLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _pendingOwners = await _adminService.getPendingOwners();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isUsersLoading = false;
      notifyListeners();
    }
  }

  // ========== VALIDATION ACTIONS ==========

  Future<bool> validateAgent(int agentId, {String? action, String? notes}) async {
    try {
      final result = await _adminService.validateAgent(agentId, action: action, notes: notes);
      if (result['success'] ?? false) {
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

  Future<bool> validateOwner(int ownerId, {String? action, String? notes}) async {
    try {
      final result = await _adminService.validateOwner(ownerId, action: action, notes: notes);
      if (result['success'] ?? false) {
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

  Future<bool> rejectAgent(int agentId, {String? notes}) async {
    try {
      final result = await _adminService.validateAgent(agentId, action: 'reject', notes: notes);
      if (result['success'] ?? false) {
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

  // ========== PROPERTY MANAGEMENT ==========

  Future<void> fetchAllProperties({String? status}) async {
    _isPropertiesLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allProperties = await _adminService.getAllProperties(status: status);
      _allProperties.sort((a, b) => (b.createdAt ?? DateTime.now()).compareTo(a.createdAt ?? DateTime.now()));
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isPropertiesLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteProperty(int propertyId) async {
    try {
      final result = await _adminService.deleteProperty(propertyId);
      if (result) {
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

  Future<Property?> getPropertyDetail(int propertyId) async {
    try {
      return await _adminService.getPropertyDetail(propertyId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<List<Property>> getNewProperties() async {
    try {
      return await _adminService.getNewProperties();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<List<Property>> getRejectedProperties() async {
    try {
      return await _adminService.getRejectedProperties();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getPropertyNotifications() async {
    try {
      return await _adminService.getPropertyNotifications();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  // ========== PROPERTY VALIDATION (API v2) ==========

  Future<List<Property>> fetchNewProperties() async {
    try {
      return await _adminService.getNewProperties();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<List<Property>> fetchRejectedProperties() async {
    try {
      return await _adminService.getRejectedProperties();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<Map<String, dynamic>> validateProperty(int propertyId, int stars) async {
    try {
      final result = await _adminService.validateProperty(propertyId, stars);
      if (result['success'] == true) {
        notifyListeners();
      }
      return result;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> rejectProperty(int propertyId, String reason) async {
    try {
      final result = await _adminService.rejectProperty(propertyId, reason: reason);
      if (result['success'] == true) {
        notifyListeners();
      }
      return result;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return {'success': false, 'message': e.toString()};
    }
  }

  // ========== USER MANAGEMENT ==========

  Future<void> fetchAllUsers() async {
    _isUsersLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Ne plus filtrer par 'validated' uniquement, charger tous les utilisateurs
      final result = await _adminService.getAllUsers();
      _allUsers = result['users'] ?? [];
      
      await Future.wait([
        fetchAllAgents(),
        fetchAllOwners(),
      ]);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isUsersLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllAgents() async {
    _isUsersLoading = true; // Still users category
    _errorMessage = null;
    notifyListeners();

    try {
      _allAgents = await _adminService.getAllAgents();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isUsersLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllOwners() async {
    _isUsersLoading = true; // Still users category
    _errorMessage = null;
    notifyListeners();

    try {
      _allOwners = await _adminService.getAllOwners();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isUsersLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateUserStatus(int userId, String status) async {
    try {
      final result = await _adminService.updateUserStatus(userId, status);
      if (result['success'] ?? false) {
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

  // ========== USER CREATION ==========

  Future<Map<String, dynamic>> createOwner({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final result = await _adminService.createOwner({
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'phone': phone,
        'password': password,
      });
      if (result['success'] == true) {
        await fetchAllOwners();
        notifyListeners();
      }
      return result;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> createAgent({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final result = await _adminService.createAgent({
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'phone': phone,
        'password': password,
      });
      if (result['success'] == true) {
        await fetchAllAgents();
        notifyListeners();
      }
      return result;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return {'success': false, 'message': e.toString()};
    }
  }

  // ========== TRANSACTION MANAGEMENT ==========

  Future<void> fetchAllTransactions({String? status}) async {
    _isTransactionsLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allTransactions = await _transactionService.getAllTransactions(status: status);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isTransactionsLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPendingTransactions() async {
    _isTransactionsLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _pendingTransactions = await _transactionService.getPendingTransactions();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isTransactionsLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTransactionStats() async {
    try {
      _transactionStats = await _transactionService.getTransactionStats();
    } catch (e) {
      // Handle error silently
    }
  }

  Future<bool> verifyTransaction(int transactionId, {String? notes}) async {
    try {
      final result = await _transactionService.verifyTransaction(transactionId, notes: notes);
      if (result['success'] == true) {
        _pendingTransactions.removeWhere((tx) => tx.id == transactionId);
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

  // ========== WITHDRAWALS ==========

  Future<void> fetchWithdrawals({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _withdrawals = await _adminService.getWithdrawals(status: status);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> approveWithdrawal(int withdrawalId) async {
    try {
      final result = await _adminService.approveWithdrawal(withdrawalId);
      if (result['success'] == true) {
        await fetchWithdrawals();
        notifyListeners();
      }
      return result;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> rejectWithdrawal(int withdrawalId, {String? reason}) async {
    try {
      final result = await _adminService.rejectWithdrawal(withdrawalId, reason: reason);
      if (result['success'] == true) {
        await fetchWithdrawals();
        notifyListeners();
      }
      return result;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return {'success': false, 'message': e.toString()};
    }
  }

  // ========== UTILITIES ==========

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
