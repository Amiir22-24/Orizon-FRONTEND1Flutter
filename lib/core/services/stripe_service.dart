// lib/core/services/stripe_service.dart
//
// Stripe Payment Service
// Handles Stripe payment integration for the app
// Uses Stripe Payment Intents API

import 'api_service.dart';

class StripeService {
  // Base URL for Stripe API (through your backend)
  static const String _baseUrl = '/stripe';

  /// Create a PaymentIntent with Stripe
  /// Returns client_secret for frontend confirmation
  static Future<Map<String, dynamic>> createPaymentIntent({
    required double amount,
    required String currency,
    required String paymentType,
    required int propertyId,
    int? contractId,
    String? description,
  }) async {
    try {
      final response = await ApiService.post('$_baseUrl/create-payment-intent', data: {
        'amount': amount,
        'currency': currency,
        'payment_type': paymentType,
        'property_id': propertyId,
        if (contractId != null) 'contract_id': contractId,
        'description': description ?? 'Paiement via Orizon Immo',
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data['success'] == true) {
          return {
            'success': true,
            'client_secret': data['data']['client_secret'],
            'payment_intent_id': data['data']['payment_intent_id'],
            'amount': data['data']['amount'],
            'currency': data['data']['currency'],
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Erreur lors de la création du paiement',
          };
        }
      }

      return {
        'success': false,
        'message': 'Erreur de connexion: ${response.statusCode}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur: $e',
      };
    }
  }

  /// Confirm a PaymentIntent after card details are collected
  static Future<Map<String, dynamic>> confirmPayment({
    required String paymentIntentId,
    required String paymentMethodId,
  }) async {
    try {
      final response = await ApiService.post('$_baseUrl/confirm-payment', data: {
        'payment_intent_id': paymentIntentId,
        'payment_method_id': paymentMethodId,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        return {
          'success': data['success'] ?? false,
          'status': data['data']['status'] ?? 'unknown',
          'message': data['message'],
        };
      }

      return {
        'success': false,
        'message': 'Erreur de connexion: ${response.statusCode}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur: $e',
      };
    }
  }

  /// Check the status of a PaymentIntent
  static Future<Map<String, dynamic>> checkPaymentStatus(String paymentIntentId) async {
    try {
      final response = await ApiService.get('$_baseUrl/payment-status/$paymentIntentId');

      if (response.statusCode == 200) {
        final data = response.data;
        return {
          'success': true,
          'status': data['data']['status'] ?? 'unknown',
          'amount': data['data']['amount'] ?? 0,
          'currency': data['data']['currency'] ?? 'xof',
        };
      }

      return {
        'success': false,
        'message': 'Erreur de connexion: ${response.statusCode}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur: $e',
      };
    }
  }

  /// Get available payment methods for the user
  static Future<List<Map<String, dynamic>>> getSavedPaymentMethods(int userId) async {
    try {
      final response = await ApiService.get('$_baseUrl/methods/$userId');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  /// Create a setup intent to save card for future payments
  static Future<Map<String, dynamic>> createSetupIntent() async {
    try {
      final response = await ApiService.post('$_baseUrl/create-setup-intent', data: {});

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return {
            'success': true,
            'client_secret': data['data']['client_secret'],
          };
        }
      }

      return {
        'success': false,
        'message': 'Erreur lors de la configuration du paiement',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur: $e',
      };
    }
  }

  /// Refund a payment
  static Future<Map<String, dynamic>> refundPayment({
    required String paymentIntentId,
    double? amount,
    String? reason,
  }) async {
    try {
      final response = await ApiService.post('$_baseUrl/refund', data: {
        'payment_intent_id': paymentIntentId,
        if (amount != null) 'amount': amount,
        'reason': reason ?? 'requested_by_customer',
      });

      if (response.statusCode == 200) {
        final data = response.data;
        return {
          'success': data['success'] ?? false,
          'refund_id': data['data']['id'] ?? '',
          'status': data['data']['status'] ?? 'pending',
        };
      }

      return {
        'success': false,
        'message': 'Erreur de connexion: ${response.statusCode}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur: $e',
      };
    }
  }

  /// Calculate processing fee (usually 2.9% + 0.30 XOF for Stripe)
  static double calculateFee(double amount) {
    // Stripe fee: 2.9% + 0.30 (in cents)
    // Assuming amount is in XOF (no decimals)
    return (amount * 0.029 + 0.30).roundToDouble();
  }

  /// Get total amount including fees
  static double getTotalWithFee(double amount) {
    return amount + calculateFee(amount);
  }
}

