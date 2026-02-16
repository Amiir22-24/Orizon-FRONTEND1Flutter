// lib/core/models/payment.dart

// Helper function to safely convert various types to double
double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) {
    final parsed = double.tryParse(value);
    return parsed ?? 0.0;
  }
  return 0.0;
}

// Helper function to safely convert various types to int
int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) {
    final parsed = int.tryParse(value.split('.')[0]);
    return parsed ?? 0;
  }
  return 0;
}

class Payment {
  final int id;
  final int userId;
  final int propertyId;
  final String paymentType; // rent, deposit, fee
  final double amount;
  final String currency;
  final String paymentMethod; // tmoney, flooz, bank
  final String status; // pending, completed, failed
  final String? transactionId;
  final String? ussdCode;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Payment({
    required this.id,
    required this.userId,
    required this.propertyId,
    required this.paymentType,
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    required this.status,
    this.transactionId,
    this.ussdCode,
    this.createdAt,
    this.updatedAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: _toInt(json['id']),
      userId: _toInt(json['user_id']),
      propertyId: _toInt(json['property_id']),
      paymentType: json['payment_type'] ?? 'rent',
      amount: _toDouble(json['amount']),
      currency: json['currency'] ?? 'XOF',
      paymentMethod: json['payment_method'] ?? 'tmoney',
      status: json['status'] ?? 'pending',
      transactionId: json['transaction_id'],
      ussdCode: json['ussd_code'],
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.tryParse(json['updated_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'property_id': propertyId,
      'payment_type': paymentType,
      'amount': amount,
      'currency': currency,
      'payment_method': paymentMethod,
      'status': status,
      'transaction_id': transactionId,
      'ussd_code': ussdCode,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  String get formattedAmount {
    return '$amount $currency';
  }

  bool get isPending => status == 'pending';
  bool get isCompleted => status == 'completed';
  bool get isFailed => status == 'failed';
}

