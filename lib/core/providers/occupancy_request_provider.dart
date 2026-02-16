// lib/core/providers/occupancy_request_provider.dart
//
// Provider pour gérer les demandes d'occupation de propriétés
// Gère l'état des demandes client, agent et owner

import 'package:flutter/material.dart';
import '../models/occupancy_request.dart';
import '../models/property.dart';
import '../services/occupancy_request_service.dart';
import '../services/occupancy_service.dart';
import '../services/chat_service.dart';

class OccupancyRequestProvider with ChangeNotifier {
  final OccupancyRequestService _requestService = OccupancyRequestService();
  final OccupancyService _occupancyService = OccupancyService();
  final ChatService _chatService = ChatService();

  // Client requests
  List<OccupancyRequest> _clientRequests = [];
  List<Property> _clientOccupiedProperties = [];
  bool _isLoadingClient = false;
  String? _errorMessage;

  // Agent pending requests
  List<OccupancyRequest> _agentPendingRequests = [];
  bool _isLoadingAgent = false;

  // Owner pending requests
  List<OccupancyRequest> _ownerPendingRequests = [];
  bool _isLoadingOwner = false;

  // Current selected request
  OccupancyRequest? _selectedRequest;

  // Getters
  List<OccupancyRequest> get clientRequests => _clientRequests;
  List<Property> get clientOccupiedProperties => _clientOccupiedProperties;
  bool get isLoadingClient => _isLoadingClient;
  String? get errorMessage => _errorMessage;

  List<OccupancyRequest> get agentPendingRequests => _agentPendingRequests;
  bool get isLoadingAgent => _isLoadingAgent;

  List<OccupancyRequest> get ownerPendingRequests => _ownerPendingRequests;
  bool get isLoadingOwner => _isLoadingOwner;

  OccupancyRequest? get selectedRequest => _selectedRequest;

  // ========== CLIENT METHODS ==========

  /// Charger les demandes d'occupation du client
  Future<void> loadClientRequests({required int clientId, int page = 1}) async {
    _isLoadingClient = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _clientRequests = await _requestService.getClientRequests(
        clientId: clientId,
        page: page,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoadingClient = false;
      notifyListeners();
    }
  }

  /// Charger les propriétés occupées par le client
  Future<void> loadClientOccupiedProperties({required int clientId, int page = 1}) async {
    _isLoadingClient = true;
    notifyListeners();

    try {
      _clientOccupiedProperties = await _occupancyService.getClientOccupiedProperties(
        clientId: clientId,
        page: page,
      );
    } catch (e) {
      _clientOccupiedProperties = [];
    } finally {
      _isLoadingClient = false;
      notifyListeners();
    }
  }

  /// Créer une demande d'occupation
  Future<bool> createOccupancyRequest({
    required int propertyId,
    required int clientId,
    int? agentId,
    String? message,
  }) async {
    _isLoadingClient = true;
    notifyListeners();

    try {
      final request = await _requestService.createRequest(
        propertyId: propertyId,
        clientId: clientId,
        agentId: agentId,
        message: message,
      );

      if (request != null) {
        _clientRequests.insert(0, request);
        _isLoadingClient = false;
        notifyListeners();
        return true;
      }

      _errorMessage = 'Erreur lors de la création de la demande';
      _isLoadingClient = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoadingClient = false;
      notifyListeners();
      return false;
    }
  }

  /// Annuler une demande d'occupation
  Future<bool> cancelRequest(int requestId) async {
    try {
      final success = await _requestService.cancelRequest(requestId);
      
      if (success) {
        _clientRequests.removeWhere((r) => r.id == requestId);
        notifyListeners();
      }
      
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  /// Libérer une propriété (abandon)
  Future<bool> releaseProperty({
    required int propertyId,
    required int clientId,
    String? reason,
  }) async {
    try {
      final success = await _requestService.releaseProperty(
        propertyId: propertyId,
        clientId: clientId,
        reason: reason,
      );

      if (success) {
        _clientOccupiedProperties.removeWhere((p) => p.id == propertyId);
        notifyListeners();
      }

      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // ========== AGENT METHODS ==========

  /// Charger les demandes en attente pour l'agent
  Future<void> loadAgentPendingRequests({required int agentId, int page = 1}) async {
    _isLoadingAgent = true;
    notifyListeners();

    try {
      _agentPendingRequests = await _requestService.getAgentPendingRequests(
        agentId: agentId,
        page: page,
      );
    } catch (e) {
      _agentPendingRequests = [];
    } finally {
      _isLoadingAgent = false;
      notifyListeners();
    }
  }

  /// Approuver une demande (Agent)
  Future<bool> agentApproveRequest({
    required int requestId,
    String? notes,
  }) async {
    try {
      final success = await _requestService.agentApprove(
        requestId: requestId,
        notes: notes,
      );

      if (success) {
        // Remove from pending list
        _agentPendingRequests.removeWhere((r) => r.id == requestId);
        notifyListeners();
      }

      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  /// Refuser une demande (Agent)
  Future<bool> agentRejectRequest({
    required int requestId,
    required String reason,
  }) async {
    try {
      final success = await _requestService.agentReject(
        requestId: requestId,
        reason: reason,
      );

      if (success) {
        _agentPendingRequests.removeWhere((r) => r.id == requestId);
        notifyListeners();
      }

      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // ========== OWNER METHODS ==========

  /// Charger les demandes en attente pour le propriétaire
  Future<void> loadOwnerPendingRequests({required int ownerId, int page = 1}) async {
    _isLoadingOwner = true;
    notifyListeners();

    try {
      _ownerPendingRequests = await _requestService.getOwnerPendingRequests(
        ownerId: ownerId,
        page: page,
      );
    } catch (e) {
      _ownerPendingRequests = [];
    } finally {
      _isLoadingOwner = false;
      notifyListeners();
    }
  }

  /// Approuver une demande (Owner)
  Future<bool> ownerApproveRequest({
    required int requestId,
    required int propertyId,
    required int clientId,
    required int ownerId,
    String? notes,
  }) async {
    try {
      final success = await _requestService.ownerApprove(
        requestId: requestId,
        notes: notes,
      );

      if (success) {
        _ownerPendingRequests.removeWhere((r) => r.id == requestId);
        
        // Create conversation between owner and client
        await _createOwnerClientConversation(
          propertyId: propertyId,
          ownerId: ownerId,
          clientId: clientId,
        );
        
        notifyListeners();
      }

      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  /// Refuser une demande (Owner)
  Future<bool> ownerRejectRequest({
    required int requestId,
    required String reason,
  }) async {
    try {
      final success = await _requestService.ownerReject(
        requestId: requestId,
        reason: reason,
      );

      if (success) {
        _ownerPendingRequests.removeWhere((r) => r.id == requestId);
        notifyListeners();
      }

      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // ========== HELPER METHODS ==========

  /// Créer une conversation entre owner et client après approbation
  Future<void> _createOwnerClientConversation({
    required int propertyId,
    required int ownerId,
    required int clientId,
  }) async {
    try {
      await _chatService.startConversation(
        propertyId: propertyId,
        clientId: clientId,
        initialMessage: 'Conversation démarrée suite à l\'approbation de l\'occupation.',
      );
    } catch (e) {
      // Silently fail - conversation is not critical
    }
  }

  /// Sélectionner une demande pour affichage détaillé
  void selectRequest(OccupancyRequest? request) {
    _selectedRequest = request;
    notifyListeners();
  }

  /// Effacer le message d'erreur
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Effacer toutes les données
  void clearAll() {
    _clientRequests = [];
    _clientOccupiedProperties = [];
    _agentPendingRequests = [];
    _ownerPendingRequests = [];
    _selectedRequest = null;
    _errorMessage = null;
    notifyListeners();
  }

  // ========== COMPUTED PROPERTIES ==========

  /// Nombre de demandes en attente pour l'agent
  int get agentPendingCount => _agentPendingRequests.length;

  /// Nombre de demandes en attente pour le owner
  int get ownerPendingCount => _ownerPendingRequests.length;

  /// Demandes du client en attente
  List<OccupancyRequest> get clientPendingRequests => 
      _clientRequests.where((r) => r.isPending).toList();

  /// Demandes du client approuvées
  List<OccupancyRequest> get clientApprovedRequests => 
      _clientRequests.where((r) => r.isApproved).toList();

  /// Demandes du client refusées
  List<OccupancyRequest> get clientRejectedRequests => 
      _clientRequests.where((r) => r.isRejected).toList();
}
