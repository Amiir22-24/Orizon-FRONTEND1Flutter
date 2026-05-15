import 'api_service.dart';
import '../models/contract.dart';

class ContractService {
  // Get all contracts
  Future<List<Contract>> getContracts({String? status, int page = 1}) async {
    try {
      final response = await ApiService.get('/owner/contracts', params: {
        if (status != null) 'status': status,
        'page': page,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          // Handle paginated response like owner_service
          final dataMap = data['data'] as Map<String, dynamic>?;
          final contractsList = dataMap?['data'] as List?;
          if (contractsList != null) {
            return contractsList
                .where((json) => json != null && json is Map<String, dynamic>)
                .map((json) => Contract.fromJson(json as Map<String, dynamic>))
                .toList();
          }
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // Create contract
  Future<Contract> createContract(Map<String, dynamic> data) async {
    try {
      final response = await ApiService.post('/contracts', data: data);

      if (response.statusCode == 201) {
        final responseData = response.data;
        if (responseData['success']) {
          return Contract.fromJson(responseData['data']);
        }
      }

      throw Exception('Erreur lors de la création du contrat');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Get contract by ID
  Future<Contract?> getContractById(int contractId) async {
    try {
      final response = await ApiService.get('/contracts/$contractId');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return Contract.fromJson(data['data']);
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // Update contract
  Future<Contract> updateContract(int contractId, Map<String, dynamic> data) async {
    try {
      final response = await ApiService.put('/contracts/$contractId', data: data);

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData['success']) {
          return Contract.fromJson(responseData['data']);
        }
      }

      throw Exception('Erreur lors de la mise à jour du contrat');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Sign contract
  Future<Map<String, dynamic>> signContract(int contractId, String signature) async {
    try {
      final response = await ApiService.post('/contracts/$contractId/sign', data: {
        'signature': signature,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        return {
          'success': data['success'] ?? false,
          'message': data['message'],
        };
      }

      return {'success': false, 'message': 'Erreur lors de la signature'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Terminate contract
  Future<Map<String, dynamic>> terminateContract(int contractId, {String? reason}) async {
    try {
      final response = await ApiService.post('/contracts/$contractId/terminate', data: {
        if (reason != null) 'reason': reason,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        return {
          'success': data['success'] ?? false,
          'message': data['message'],
        };
      }

      return {'success': false, 'message': 'Erreur lors de la résiliation'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Get contract payments
  Future<List<Map<String, dynamic>>> getContractPayments(int contractId) async {
    try {
      final response = await ApiService.get('/contracts/$contractId/payments');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // Download contract PDF
  Future<String?> downloadContractPdf(int contractId) async {
    try {
      final response = await ApiService.get('/contracts/$contractId/download');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return data['data']['pdf_url'];
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // Get contract templates
  Future<List<Map<String, dynamic>>> getContractTemplates() async {
    try {
      final response = await ApiService.get('/contracts/templates');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // Calculate contract commission
  Map<String, dynamic> calculateCommission(double amount, double commissionRate) {
    final commission = amount * (commissionRate / 100);
    final ownerAmount = amount - commission;

    return {
      'total_amount': amount,
      'commission_rate': commissionRate,
      'commission_amount': commission,
      'owner_amount': ownerAmount,
    };
  }
}
