import 'package:flutter/material.dart';
import '../services/occupancy_request_service.dart';
import '../services/occupancy_service.dart';
import '../models/occupancy_request.dart';
import '../models/occupancy_contract.dart';
import 'package:image_picker/image_picker.dart';

class OccupancyRequestProvider with ChangeNotifier {
  final OccupancyRequestService _requestService = OccupancyRequestService();
  final OccupancyService _occupancyService = OccupancyService();

  List<OccupancyRequest> _pendingRequests = [];
  List<OccupancyContract> _ownerContracts = [];
  List<OccupancyContract> _allContracts = []; // Admin section
  bool _isLoading = false;
  String? _errorMessage;

  List<OccupancyRequest> get pendingRequests => _pendingRequests;
  List<OccupancyContract> get ownerContracts => _ownerContracts;
  List<OccupancyContract> get allContracts => _allContracts;
  bool get isLoading => _isLoading;
String? get errorMessage => _errorMessage;

  /// Agent section
  List<OccupancyRequest> _agentPendingRequests = [];
  List<OccupancyRequest> get agentPendingRequests => _agentPendingRequests;
  bool _isLoadingAgent = false;
  bool get isLoadingAgent => _isLoadingAgent;

  /// Fetch pending occupancy requests for owner
Future<void> fetchPendingRequests({required int ownerId, int page = 1}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
_pendingRequests = await _requestService.getOwnerPendingRequests(ownerId: ownerId, page: page);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch owner's occupancy contracts
  Future<void> fetchOwnerContracts({int page = 1}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _ownerContracts = await _occupancyService.getOwnerContracts(page: page);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch all platform contracts (Admin)
  Future<void> fetchAllContractsAdmin({int page = 1}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allContracts = await _occupancyService.getAllOccupiedProperties(page: page);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Approve occupancy request
  Future<bool> approveRequest(int requestId, {String? notes}) async {
    final success = await _requestService.ownerApprove(requestId: requestId, notes: notes);
    if (success) {
      _pendingRequests.removeWhere((r) => r.id == requestId);
      notifyListeners();
    }
    return success;
  }

  /// Reject occupancy request
  Future<bool> rejectRequest(int requestId, String reason) async {
    final success = await _requestService.ownerReject(requestId: requestId, reason: reason);
    if (success) {
      _pendingRequests.removeWhere((r) => r.id == requestId);
      notifyListeners();
    }
    return success;
  }

  /// Load agent pending requests
  Future<void> loadAgentPendingRequests({required int agentId, int page = 1}) async {
    _isLoadingAgent = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _agentPendingRequests = await _requestService.getAgentPendingRequests(agentId: agentId, page: page);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoadingAgent = false;
      notifyListeners();
    }
  }

  /// Create a new occupancy request
  Future<bool> createOccupancyRequest(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final request = await _requestService.createRequest(
        propertyId: data['property_id'],
        clientId: data['client_id'],
        agentId: data['agent_id'],
        ownerId: data['owner_id'],
        message: data['message'],
        contractFile: data['contract_file'],
      );
      return request != null;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Agent approve
  Future<bool> agentApproveRequest(int requestId) async {
    _isLoadingAgent = true;
    notifyListeners();
    try {
      final success = await _requestService.agentApprove(requestId: requestId);
      if (success) {
        _agentPendingRequests.removeWhere((r) => r.id == requestId);
      }
      return success;
    } finally {
      _isLoadingAgent = false;
      notifyListeners();
    }
  }

  /// Agent reject
  Future<bool> agentRejectRequest(int requestId, String reason) async {
    _isLoadingAgent = true;
    notifyListeners();
    try {
      final success = await _requestService.agentReject(requestId: requestId, reason: reason);
      if (success) {
        _agentPendingRequests.removeWhere((r) => r.id == requestId);
      }
      return success;
    } finally {
      _isLoadingAgent = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
