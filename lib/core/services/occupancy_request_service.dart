// lib/core/services/occupancy_request_service.dart
//
// Service pour gérer les demandes d'occupation de propriétés
// API: POST occupancy-requests, GET pending requests, PUT approve/reject

import 'api_service.dart';
import '../models/occupancy_request.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class OccupancyRequestService {
  /// Créer une nouvelle demande d'occupation
  Future<OccupancyRequest?> createRequest({
    required int propertyId,
    required int clientId,
    int? agentId,
    int? ownerId,
    String? message,
    XFile? contractFile,
  }) async {
    try {
      dynamic data;
      if (contractFile != null) {
        MultipartFile multipartFile;
        
        if (kIsWeb) {
          final bytes = await contractFile.readAsBytes();
          multipartFile = MultipartFile.fromBytes(
            bytes,
            filename: contractFile.name,
          );
        } else {
          multipartFile = await MultipartFile.fromFile(
            contractFile.path,
            filename: contractFile.name,
          );
        }

        data = FormData.fromMap({
          'property_id': propertyId,
          'client_id': clientId,
          if (agentId != null) 'agent_id': agentId,
          if (ownerId != null) 'owner_id': ownerId,
          if (message != null) 'message': message,
          'start_date': DateTime.now().add(const Duration(days: 1)).toIso8601String(),
          'end_date': DateTime.now().add(const Duration(days: 365)).toIso8601String(),
          'contract_file': multipartFile,
        });
      } else {
        data = {
          'property_id': propertyId,
          'client_id': clientId,
          if (agentId != null) 'agent_id': agentId,
          if (ownerId != null) 'owner_id': ownerId,
          if (message != null) 'message': message,
          'start_date': DateTime.now().add(const Duration(days: 1)).toIso8601String(),
          'end_date': DateTime.now().add(const Duration(days: 365)).toIso8601String(),
        };
      }

      final response = await ApiService.post('/occupancy-requests', data: data);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = response.data;
        if (responseData['success'] == true && responseData['data'] != null) {
          return OccupancyRequest.fromJson(responseData['data']);
        }
      }

      throw Exception('Erreur serveur (${response.statusCode}): ${response.data['message'] ?? 'Réponse inattendue'}');
    } on DioException catch (e) {
      final message = e.response?.data != null && e.response?.data['message'] != null
          ? e.response?.data['message']
          : e.message;
      throw Exception('Erreur de soumission: $message');
    } catch (e) {
      throw Exception('Erreur inattendue: $e');
    }
  }

  /// Récupérer les demandes d'un client
  Future<List<OccupancyRequest>> getClientRequests({
    required int clientId, 
    int page = 1
  }) async {
    try {
      final response = await ApiService.get('/client/occupancy-requests', params: {
        'client_id': clientId,
        'page': page,
        'per_page': 20,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return _parseListFromResponse(data['data']);
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  /// Récupérer les demandes en attente pour un agent
  Future<List<OccupancyRequest>> getAgentPendingRequests({
    required int agentId, 
    int page = 1
  }) async {
    try {
      final response = await ApiService.get('/agent/occupancy-requests/pending', params: {
        'agent_id': agentId,
        'page': page,
        'per_page': 20,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return _parseListFromResponse(data['data']);
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  /// Récupérer les demandes en attente pour un propriétaire
  Future<List<OccupancyRequest>> getOwnerPendingRequests({
    required int ownerId, 
    int page = 1
  }) async {
    try {
      final response = await ApiService.get('/owner/occupancy-requests/pending', params: {
        'owner_id': ownerId,
        'page': page,
        'per_page': 20,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return _parseListFromResponse(data['data']);
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  /// Récupérer une demande spécifique
  Future<OccupancyRequest?> getRequest(int requestId) async {
    try {
      final response = await ApiService.get('/occupancy-requests/$requestId');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return OccupancyRequest.fromJson(data['data']);
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// Agent approuve une demande
  Future<bool> agentApprove({
    required int requestId,
    String? notes,
  }) async {
    try {
      final response = await ApiService.post('/occupancy-requests/$requestId/agent-approve', data: {
        if (notes != null) 'notes': notes,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        return data['success'] == true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Agent refuse une demande
  Future<bool> agentReject({
    required int requestId,
    required String reason,
  }) async {
    try {
      final response = await ApiService.post('/occupancy-requests/$requestId/agent-reject', data: {
        'reason': reason,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        return data['success'] == true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Owner approuve une demande
  Future<bool> ownerApprove({
    required int requestId,
    String? notes,
  }) async {
    try {
      final response = await ApiService.post('/occupancy-requests/$requestId/owner-approve', data: {
        if (notes != null) 'notes': notes,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        return data['success'] == true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Owner refuse une demande
  Future<bool> ownerReject({
    required int requestId,
    required String reason,
  }) async {
    try {
      final response = await ApiService.post('/occupancy-requests/$requestId/owner-reject', data: {
        'reason': reason,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        return data['success'] == true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Client annule sa demande
  Future<bool> cancelRequest(int requestId) async {
    try {
      final response = await ApiService.post('/occupancy-requests/$requestId/cancel', data: {});

      if (response.statusCode == 200) {
        final data = response.data;
        return data['success'] == true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Libérer une propriété (client abandonne)
  Future<bool> releaseProperty({
    required int propertyId,
    required int clientId,
    String? reason,
  }) async {
    try {
      final response = await ApiService.post('/properties/$propertyId/release', data: {
        'client_id': clientId,
        if (reason != null) 'reason': reason,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        return data['success'] == true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Helper pour parser la liste des demandes
  List<OccupancyRequest> _parseListFromResponse(dynamic data) {
    try {
      if (data is List) {
        return data
            .where((json) => json != null && json is Map<String, dynamic>)
            .map((json) => OccupancyRequest.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      if (data is Map<String, dynamic> && data['data'] is List) {
        final list = data['data'] as List;
        return list
            .where((json) => json != null && json is Map<String, dynamic>)
            .map((json) => OccupancyRequest.fromJson(json as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      return [];
    }

    return [];
  }
}
