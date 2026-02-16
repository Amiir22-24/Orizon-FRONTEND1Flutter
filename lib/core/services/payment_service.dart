// lib/core/services/payment_service.dart
import 'api_service.dart';
import '../models/payment.dart';

class PaymentService {
  // Create payment
  Future<Payment> createPayment(Map<String, dynamic> data) async {
    try {
      final response = await ApiService.post('/payments', data: data);

      if (response.statusCode == 201) {
        final responseData = response.data;
        if (responseData['success']) {
          return Payment.fromJson(responseData['data']);
        }
      }

      throw Exception('Erreur lors de la création du paiement');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Initiate mobile money payment
  // Backend attend: amount, phoneNumber, operator, paymentType, propertyId?, contractId?
  Future<Map<String, dynamic>> initiateMobileMoneyPayment({
    required double amount,
    required String phoneNumber,
    required String operator, // 'toogocel' | 'moov'
    required String paymentType, // 'rent' | 'deposit' | 'commission' | 'subscription'
    int? propertyId,
    int? contractId,
  }) async {
    try {
      final response = await ApiService.post('/payments/mobile-money/initiate', data: {
        'amount': amount,
        'phone_number': phoneNumber,
        'operator': operator,
        'payment_type': paymentType,
        if (propertyId != null) 'property_id': propertyId,
        if (contractId != null) 'contract_id': contractId,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return {
            'success': true,
            'data': data['data'],
          };
        }
        return {'success': false, 'message': data['message']};
      }

      return {'success': false, 'message': 'Erreur lors de l\'initiation'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Verify payment - Backend attend transaction_id
  Future<Map<String, dynamic>> verifyPayment(String transactionId) async {
    try {
      final response = await ApiService.post('/payments/mobile-money/verify', data: {
        'transaction_id': transactionId,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        return {
          'success': data['success'] ?? false,
          'data': data['data'],
        };
      }

      return {'success': false, 'data': {'status': 'failed'}};
    } catch (e) {
      return {'success': false, 'data': {'status': 'failed'}};
    }
  }

  // Get payments
  Future<List<Payment>> getPayments() async {
    try {
      final response = await ApiService.get('/payments');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return (data['data'] as List)
              .map((json) => Payment.fromJson(json))
              .toList();
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // Get payment by ID
  Future<Payment?> getPaymentById(int id) async {
    try {
      final response = await ApiService.get('/payments/$id');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return Payment.fromJson(data['data']);
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // Get payment methods
  Future<List<Map<String, dynamic>>> getPaymentMethods() async {
    try {
      final response = await ApiService.get('/payments/methods');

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
}

