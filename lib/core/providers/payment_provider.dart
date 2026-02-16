// lib/core/providers/payment_provider.dart
//
// Payment Provider with Stripe Integration
// Handles all payment operations including Stripe payments
// Manages transactions, receipts, and occupied properties

import 'package:flutter/material.dart';
import '../models/payment.dart';
import '../models/receipt.dart';
import '../models/transaction.dart';
import '../models/occupancy_contract.dart';
import '../models/payment_type.dart';
import '../services/payment_service.dart';
import '../services/stripe_service.dart';
import '../services/transaction_service.dart';
import '../services/receipt_service.dart';
import '../services/occupancy_service.dart';

class PaymentProvider with ChangeNotifier {
  final PaymentService _paymentService = PaymentService();
  final TransactionService _transactionService = TransactionService();
  final ReceiptService _receiptService = ReceiptService();
  final OccupancyService _occupancyService = OccupancyService();

  // Payment data
  List<Payment> _payments = [];
  List<Transaction> _userTransactions = [];
  List<Receipt> _receipts = [];
  List<OccupancyContract> _occupiedProperties = [];
  
  // Current payment state
  Payment? _currentPayment;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Stripe payment state
  String? _clientSecret;
  String? _paymentIntentId;
  String? _stripePaymentStatus;
  double? _stripeAmount;
  
  // Mobile money state
  String? _transactionId;
  String? _ussdCode;

  // Getters
  List<Payment> get payments => _payments;
  List<Transaction> get userTransactions => _userTransactions;
  List<Receipt> get receipts => _receipts;
  List<OccupancyContract> get occupiedProperties => _occupiedProperties;
  Payment? get currentPayment => _currentPayment;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  // Stripe getters
  String? get clientSecret => _clientSecret;
  String? get paymentIntentId => _paymentIntentId;
  String? get stripePaymentStatus => _stripePaymentStatus;
  double? get stripeAmount => _stripeAmount;
  
  // Mobile money getters
  String? get transactionId => _transactionId;
  String? get ussdCode => _ussdCode;

  // ============ STRIPE PAYMENTS ============

  /// Create a Stripe PaymentIntent for the specified amount and type
  Future<bool> createStripePaymentIntent({
    required double amount,
    required String paymentType,
    required int propertyId,
    int? contractId,
    String? description,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await StripeService.createPaymentIntent(
        amount: amount,
        currency: 'xof',
        paymentType: paymentType,
        propertyId: propertyId,
        contractId: contractId,
        description: description,
      );

      if (result['success'] == true) {
        _clientSecret = result['client_secret'];
        _paymentIntentId = result['payment_intent_id'];
        _stripeAmount = result['amount'].toDouble();
        _stripePaymentStatus = 'requires_payment_method';
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _errorMessage = result['message'] ?? 'Erreur lors de la création du paiement';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Confirm Stripe payment (called after card details are collected)
  Future<bool> confirmStripePayment(String paymentMethodId) async {
    if (_paymentIntentId == null) {
      _errorMessage = 'Aucune intention de paiement active';
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await StripeService.confirmPayment(
        paymentIntentId: _paymentIntentId!,
        paymentMethodId: paymentMethodId,
      );

      if (result['success'] == true) {
        _stripePaymentStatus = result['status'];
        
        if (result['status'] == 'succeeded') {
          // Payment successful - create transaction record
          await _createTransactionFromStripe();
          _isLoading = false;
          notifyListeners();
          return true;
        } else if (result['status'] == 'requires_action') {
          // Additional authentication required
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _errorMessage = 'Le paiement a échoué. Statut: ${result['status']}';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      }

      _errorMessage = result['message'] ?? 'Erreur lors de la confirmation du paiement';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Check Stripe payment status
  Future<bool> checkStripePaymentStatus() async {
    if (_paymentIntentId == null) {
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final result = await StripeService.checkPaymentStatus(_paymentIntentId!);
      
      if (result['success'] == true) {
        _stripePaymentStatus = result['status'];
        _isLoading = false;
        notifyListeners();
        return result['status'] == 'succeeded';
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Create transaction record after successful Stripe payment
  Future<void> _createTransactionFromStripe() async {
    try {
      // The backend will create the transaction record
      // We just store the intent ID for reference
      debugPrint('Stripe payment succeeded: $_paymentIntentId');
    } catch (e) {
      debugPrint('Error creating transaction: $e');
    }
  }

  // ============ MOBILE MONEY PAYMENTS ============

  /// Initiate mobile money payment (existing method)
  Future<bool> initiateMobileMoneyPayment({
    required double amount,
    required String phoneNumber,
    required String operator,
    required String paymentType,
    int? propertyId,
    int? contractId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _paymentService.initiateMobileMoneyPayment(
        amount: amount,
        phoneNumber: phoneNumber,
        operator: operator,
        paymentType: paymentType,
        propertyId: propertyId,
        contractId: contractId,
      );

      if (result['success'] == true) {
        _transactionId = result['data']['transaction_id'];
        _ussdCode = result['data']['ussd_code'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _errorMessage = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Verify mobile money payment
  Future<String> verifyPayment(String transactionId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _paymentService.verifyPayment(transactionId);

      _isLoading = false;
      notifyListeners();

      if (result['success'] == true) {
        return result['data']['status'];
      }

      return 'failed';
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return 'failed';
    }
  }

  // ============ OCCUPIED PROPERTIES ============

  /// Fetch all occupied properties for a user (for payment)
  Future<void> fetchOccupiedProperties({int clientId = 0, int page = 1}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _occupiedProperties = await _occupancyService.getClientContracts(page: page);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get default payment amount for a property and type
  double getDefaultPaymentAmount(int propertyId, String paymentType) {
    final property = _occupiedProperties.firstWhere(
      (p) => p.propertyId == propertyId,
      orElse: () => OccupancyContract(
        id: 0,
        propertyId: propertyId,
        clientId: 0,
        ownerId: 0,
        startDate: DateTime.now(),
        status: 'active',
        amount: 0,
        paymentMethod: 'tmoney',
      ),
    );

    switch (paymentType) {
      case 'monthly_rent':
        return property.amount;
      case 'security_deposit':
        return property.amount; // Usually same as monthly rent
      case 'agency_fees':
        return property.amount * 0.10; // 10% of monthly rent
      default:
        return property.amount;
    }
  }

  // ============ TRANSACTIONS & RECEIPTS ============

  Future<void> fetchPayments() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _payments = await _paymentService.getPayments();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchUserTransactions(int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _userTransactions = await _transactionService.getTransactionsByUser(userId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchReceipts({int? userId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _receipts = await _receiptService.getReceiptsByUser(userId ?? 0);
    } catch (e) {
      _errorMessage = e.toString();
      _receipts = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============ STATE MANAGEMENT ============

  void clearPaymentData() {
    _currentPayment = null;
    _clientSecret = null;
    _paymentIntentId = null;
    _stripePaymentStatus = null;
    _stripeAmount = null;
    _transactionId = null;
    _ussdCode = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearStripeData() {
    _clientSecret = null;
    _paymentIntentId = null;
    _stripePaymentStatus = null;
    _stripeAmount = null;
    notifyListeners();
  }

  // ============ HELPER METHODS ============

  /// Calculate processing fee for Stripe
  static double calculateStripeFee(double amount) {
    return StripeService.calculateFee(amount);
  }

  /// Get total with fee
  static double getTotalWithFee(double amount) {
    return StripeService.getTotalWithFee(amount);
  }

  /// Get payment type info
  static List<PaymentTypeInfo> getPaymentTypes() {
    return PaymentTypeInfo.allPaymentTypesWithInfo;
  }
}

