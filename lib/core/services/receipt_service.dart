// lib/core/services/receipt_service.dart
import 'api_service.dart';
import '../models/receipt.dart';

class ReceiptService {
  // Fetch all receipts for a user
  Future<List<Receipt>> getReceiptsByUser(int userId) async {
    try {
      // TODO: Backend route missing - use /contracts instead
      final response = await ApiService.get('/contracts', params: {'user_id': userId});
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> receiptsData = data['data'];
          return receiptsData.map((data) => Receipt.fromJson(data)).toList();
        }
      }
      
      return [];
    } catch (e) {
      throw Exception('Erreur lors de la récupération des reçus: $e');
    }
  }

  // Fetch receipt by ID
  Future<Receipt> getReceiptById(String receiptId) async {
    try {
      final response = await ApiService.get('/receipts/$receiptId');
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return Receipt.fromJson(data['data']);
        }
      }
      
      throw Exception('Reçu non trouvé');
    } catch (e) {
      throw Exception('Erreur lors de la récupération du reçu: $e');
    }
  }

  // Generate PDF receipt
  Future<String> generatePdfReceipt(String receiptId) async {
    try {
      final response = await ApiService.get('/receipts/$receiptId/pdf');
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return data['data']['pdf_url'] ?? '';
        }
      }
      
      throw Exception('Erreur lors de la génération du PDF');
    } catch (e) {
      throw Exception('Erreur lors de la génération du PDF: $e');
    }
  }

  // Create receipt from transaction (for automatic generation)
  Future<Receipt> createReceiptFromTransaction({
    required int transactionId,
    required int clientId,
    required String clientName,
    required String clientPhone,
    required int ownerId,
    required String ownerName,
    required String ownerPhone,
  }) async {
    try {
      final response = await ApiService.post('/receipts/generate', data: {
        'transaction_id': transactionId,
        'client_id': clientId,
        'client_name': clientName,
        'client_phone': clientPhone,
        'owner_id': ownerId,
        'owner_name': ownerName,
        'owner_phone': ownerPhone,
      });
      
      if (response.statusCode == 201) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return Receipt.fromJson(data['data']);
        }
      }
      
      throw Exception('Erreur lors de la génération du reçu');
    } catch (e) {
      throw Exception('Erreur lors de la création du reçu: $e');
    }
  }

  // Get receipts by property
  Future<List<Receipt>> getReceiptsByProperty(int propertyId) async {
    try {
      final response = await ApiService.get('/receipts/property/$propertyId');
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> receiptsData = data['data'];
          return receiptsData.map((data) => Receipt.fromJson(data)).toList();
        }
      }
      
      return [];
    } catch (e) {
      throw Exception('Erreur lors de la récupération des reçus: $e');
    }
  }
}

