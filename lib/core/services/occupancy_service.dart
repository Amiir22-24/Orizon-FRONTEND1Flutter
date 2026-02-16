// lib/core/services/occupancy_service.dart
import 'api_service.dart';
import '../models/occupancy_contract.dart';
import '../models/property.dart';
import 'package:dio/dio.dart';

class OccupancyService {
  /// Create an occupancy contract
  Future<OccupancyContract> createContract({
    required int propertyId,
    required int clientId,
    required int ownerId,
    int? agentId,
    required double amount,
    required String paymentMethod,
    String? contractFilePath,
  }) async {
    try {
      final data = <String, dynamic>{
        'property_id': propertyId,
        'client_id': clientId,
        'owner_id': ownerId,
        'amount': amount,
        'payment_method': paymentMethod,
      };
      
      if (agentId != null) data['agent_id'] = agentId;

      // If there's a contract file, upload it
      String? contractUrl;
      if (contractFilePath != null) {
        final formData = FormData.fromMap({
          'contract': await MultipartFile.fromFile(contractFilePath, filename: 'contract.pdf'),
        });
        
        final uploadResponse = await ApiService.post(
          '/properties/$propertyId/contract',
          data: formData,
        );
        
        if (uploadResponse.statusCode == 200 || uploadResponse.statusCode == 201) {
          contractUrl = uploadResponse.data['data']?['contract_url'];
        }
      }

      if (contractUrl != null) {
        data['contract_url'] = contractUrl;
      }

      final response = await ApiService.post('/occupancy-contracts', data: data);

      if (response.statusCode == 201) {
        final responseData = response.data;
        if (responseData['success'] == true) {
          return OccupancyContract.fromJson(responseData['data']);
        }
      }

      throw Exception('Erreur lors de la création du contrat d\'occupation');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Get occupancy contract for a property
  Future<OccupancyContract?> getContractByProperty(int propertyId) async {
    try {
      final response = await ApiService.get('/properties/$propertyId/contract');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return OccupancyContract.fromJson(data['data']);
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get occupancy contract by ID
  Future<OccupancyContract?> getContractById(int contractId) async {
    try {
      final response = await ApiService.get('/occupancy-contracts/$contractId');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return OccupancyContract.fromJson(data['data']);
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get all contracts for an owner
  Future<List<OccupancyContract>> getOwnerContracts({int page = 1}) async {
    try {
      final response = await ApiService.get('/owner/occupancy-contracts', params: {
        'page': page,
        'per_page': 20,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          try {
            final dataMap = data['data'] as Map<String, dynamic>;
            if (dataMap['data'] is List) {
              final contractsList = dataMap['data'] as List;
              return contractsList
                  .where((json) => json != null && json is Map<String, dynamic>)
                  .map((json) => OccupancyContract.fromJson(json as Map<String, dynamic>))
                  .toList();
            }
          } catch (e) {
            return [];
          }
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  /// Get all contracts for a client (user)
  Future<List<OccupancyContract>> getClientContracts({int page = 1}) async {
    try {
      final response = await ApiService.get('/client/occupancy-contracts', params: {
        'page': page,
        'per_page': 20,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          try {
            final dataMap = data['data'] as Map<String, dynamic>;
            if (dataMap['data'] is List) {
              final contractsList = dataMap['data'] as List;
              return contractsList
                  .where((json) => json != null && json is Map<String, dynamic>)
                  .map((json) => OccupancyContract.fromJson(json as Map<String, dynamic>))
                  .toList();
            }
          } catch (e) {
            return [];
          }
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  /// Get occupied properties for a client (returns Property list)
  Future<List<Property>> getClientOccupiedProperties({required int clientId, int page = 1}) async {
    try {
      final response = await ApiService.get('/client/occupied-properties', params: {
        'client_id': clientId,
        'page': page,
        'per_page': 20,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          try {
            final dataMap = data['data'] as Map<String, dynamic>;
            if (dataMap['data'] is List) {
              final propertiesList = dataMap['data'] as List;
              return propertiesList
                  .where((json) => json != null && json is Map<String, dynamic>)
                  .map((json) => Property.fromJson(json as Map<String, dynamic>))
                  .toList();
            }
          } catch (e) {
            return [];
          }
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  /// Mark property as occupied
  Future<bool> markPropertyAsOccupied({
    required int propertyId,
    required int clientId,
    String? contractUrl,
  }) async {
    try {
      final response = await ApiService.post('/properties/$propertyId/occupy', data: {
        'client_id': clientId,
        if (contractUrl != null) 'contract_url': contractUrl,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        return data['success'] ?? false;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Release a property (mark as not occupied)
  Future<bool> releaseProperty(int propertyId) async {
    try {
      final response = await ApiService.post('/properties/$propertyId/release', data: {});

      if (response.statusCode == 200) {
        final data = response.data;
        return data['success'] ?? false;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Get all occupied properties
  Future<List<OccupancyContract>> getAllOccupiedProperties({int page = 1}) async {
    try {
      final response = await ApiService.get('/admin/occupancy-contracts', params: {
        'page': page,
        'per_page': 30,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          try {
            final dataMap = data['data'] as Map<String, dynamic>;
            if (dataMap['data'] is List) {
              final contractsList = dataMap['data'] as List;
              return contractsList
                  .where((json) => json != null && json is Map<String, dynamic>)
                  .map((json) => OccupancyContract.fromJson(json as Map<String, dynamic>))
                  .toList();
            }
          } catch (e) {
            return [];
          }
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  /// Get contract PDF URL
  Future<String?> getContractPdfUrl(int contractId) async {
    try {
      final response = await ApiService.get('/occupancy-contracts/$contractId/pdf');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return data['data']['pdf_url'] as String?;
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }
}
