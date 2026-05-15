// lib/core/services/transaction_service.dart
import 'api_service.dart';
import '../models/transaction.dart';

class TransactionService {
  // Create a new transaction (for client payments)
  Future<Transaction?> createTransaction(Transaction transaction) async {
    try {
      final response = await ApiService.post('/transactions', data: transaction.toJson());
      final data = response.data;

      if (data is Map<String, dynamic> && data['success'] == true) {
        return Transaction.fromJson(data['data']);
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // Get all transactions for admin
  Future<List<Transaction>> getAllTransactions({
    String? status,
    String? type,
    int? userId,
    int? propertyId,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };
      
      if (status != null) params['status'] = status;
      if (type != null) params['type'] = type;
      if (userId != null) params['user_id'] = userId;
      if (propertyId != null) params['property_id'] = propertyId;

      final response = await ApiService.get('/transactions', params: params);
      final data = response.data;
      


      if (data is Map<String, dynamic>) {
        if (data['success'] == true && data['data'] != null) {
          try {
            // Handle paginated response: { "success": true, "data": { "data": [...], ... } }
            final dataMap = data['data'] as Map<String, dynamic>;
            if (dataMap['data'] is List) {
              final transactionsList = dataMap['data'] as List;
              return transactionsList
                  .where((json) => json != null && json is Map<String, dynamic>)
                  .map((json) => Transaction.fromJson(json as Map<String, dynamic>))
                  .toList();
            }
          } catch (e) {

          }
        }
        
        // Fallback: try direct data list
        if (data['data'] is List) {
          return (data['data'] as List)
              .map((json) => Transaction.fromJson(json))
              .toList();
        }
      }
      
      if (data is List) {
        return data.map((json) => Transaction.fromJson(json)).toList();
      }

      return [];
    } catch (e) {

      return [];
    }
  }

  // Get transaction by ID
  Future<Transaction?> getTransactionById(int transactionId) async {
    try {
      final response = await ApiService.get('/admin/transactions/$transactionId');
      final data = response.data;
      
      if (data is Map<String, dynamic> && data['success'] == true) {
        return Transaction.fromJson(data['data']);
      }
      
      return null;
    } catch (e) {

      return null;
    }
  }

  // Verify transaction (admin action)
  Future<Map<String, dynamic>> verifyTransaction(int transactionId, {
    String? notes,
  }) async {
    try {
      final response = await ApiService.post(
        '/admin/transactions/$transactionId/verify',
        data: {
          if (notes != null) 'notes': notes,
        },
      );
      
      final data = response.data;
      return {
        'success': data['success'] ?? false,
        'message': data['message'] ?? 'Erreur lors de la vérification',
      };
    } catch (e) {

      return {'success': false, 'message': e.toString()};
    }
  }

  // Reject transaction (admin action)
  Future<Map<String, dynamic>> rejectTransaction(int transactionId, {
    required String reason,
  }) async {
    try {
      final response = await ApiService.post(
        '/admin/transactions/$transactionId/reject',
        data: {
          'reason': reason,
        },
      );
      
      final data = response.data;
      return {
        'success': data['success'] ?? false,
        'message': data['message'] ?? 'Erreur lors du rejet',
      };
    } catch (e) {

      return {'success': false, 'message': e.toString()};
    }
  }

  // Get transactions by user (for report)
  Future<List<Transaction>> getTransactionsByUser(int userId) async {
    try {
      final response = await ApiService.get('/transactions', params: {'user_id': userId});
      final data = response.data;
      
      if (data is Map<String, dynamic> && data['success'] == true) {
        if (data['data'] is List) {
          return (data['data'] as List)
              .map((json) => Transaction.fromJson(json))
              .toList();
        }
      }
      
      return [];
    } catch (e) {

      return [];
    }
  }

  // Get transactions by property
  Future<List<Transaction>> getTransactionsByProperty(int propertyId) async {
    try {
      final response = await ApiService.get('/admin/properties/$propertyId/transactions');
      final data = response.data;
      
      if (data is Map<String, dynamic> && data['success'] == true) {
        if (data['data'] is List) {
          return (data['data'] as List)
              .map((json) => Transaction.fromJson(json))
              .toList();
        }
      }
      
      return [];
    } catch (e) {

      return [];
    }
  }

  // Get transaction statistics
  Future<TransactionStats?> getTransactionStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final params = <String, dynamic>{};
      if (startDate != null) params['start_date'] = startDate.toIso8601String();
      if (endDate != null) params['end_date'] = endDate.toIso8601String();

      final response = await ApiService.get('/admin/transactions/stats', params: params);
      final data = response.data;
      
      if (data is Map<String, dynamic> && data['success'] == true) {
        return TransactionStats.fromJson(data['data']);
      }
      
      return null;
    } catch (e) {

      return null;
    }
  }

  // Get pending transactions for admin review
  Future<List<Transaction>> getPendingTransactions() async {
    try {
      final response = await ApiService.get('/admin/transactions/pending');
      final data = response.data;
      


      if (data is Map<String, dynamic>) {
        if (data['success'] == true && data['data'] != null) {
          if (data['data'] is List) {
            return (data['data'] as List)
                .map((json) => Transaction.fromJson(json))
                .toList();
          }
          
          // Handle nested structure
          try {
            final dataMap = data['data'] as Map<String, dynamic>;
            if (dataMap['transactions'] is List) {
              return (dataMap['transactions'] as List)
                  .map((json) => Transaction.fromJson(json))
                  .toList();
            }
          } catch (e) {

          }
        }
      }
      
      if (data is List) {
        return data.map((json) => Transaction.fromJson(json)).toList();
      }

      return [];
    } catch (e) {

      return [];
    }
  }

  // Get user-to-owner transactions specifically
  Future<List<Transaction>> getUserToOwnerTransactions({
    String? status,
    int page = 1,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'sender_type': 'user',
        'receiver_type': 'owner',
      };
      if (status != null) params['status'] = status;

      final response = await ApiService.get('/admin/transactions/user-owner', params: params);
      final data = response.data;
      
      if (data is Map<String, dynamic> && data['success'] == true) {
        if (data['data'] is List) {
          return (data['data'] as List)
              .map((json) => Transaction.fromJson(json))
              .toList();
        }
      }
      
      return [];
    } catch (e) {

      return [];
    }
  }

  // Export transactions to CSV/PDF
  Future<String?> exportTransactions({
    required String format, // 'csv' or 'pdf'
    String? status,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final params = <String, dynamic>{
        'format': format,
      };
      if (status != null) params['status'] = status;
      if (startDate != null) params['start_date'] = startDate.toIso8601String();
      if (endDate != null) params['end_date'] = endDate.toIso8601String();

      final response = await ApiService.get('/admin/transactions/export', params: params);
      final data = response.data;
      
      if (data is Map<String, dynamic> && data['success'] == true) {
        return data['data']['url'] as String?;
      }
      
      return null;
    } catch (e) {

      return null;
    }
  }
}

