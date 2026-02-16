// lib/core/models/receipt.dart
import 'transaction.dart';

class Receipt {
  final String id;
  final String receiptNumber;
  final int transactionId;
  final int clientId;
  final int ownerId;
  final int propertyId;
  final String propertyTitle;
  final String propertyAddress;
  final String propertyLocation;
  final String clientName;
  final String clientPhone;
  final String ownerName;
  final String ownerPhone;
  final String paymentMethod;
  final double amount;
  final String currency;
  final String transactionType;
  final DateTime paymentDate;
  final DateTime generatedAt;
  final String status;
  final String? pdfUrl;
  final String? notes;

  Receipt({
    required this.id,
    required this.receiptNumber,
    required this.transactionId,
    required this.clientId,
    required this.ownerId,
    required this.propertyId,
    required this.propertyTitle,
    required this.propertyAddress,
    required this.propertyLocation,
    required this.clientName,
    required this.clientPhone,
    required this.ownerName,
    required this.ownerPhone,
    required this.paymentMethod,
    required this.amount,
    required this.currency,
    required this.transactionType,
    required this.paymentDate,
    required this.generatedAt,
    this.status = 'completed',
    this.pdfUrl,
    this.notes,
  });

  factory Receipt.fromTransaction(Transaction transaction, {
    required int clientId,
    required String clientName,
    required String clientPhone,
    required int ownerId,
    required String ownerName,
    required String ownerPhone,
    String propertyLocation = '',
  }) {
    return Receipt(
      id: 'RCP-${transaction.id}-${DateTime.now().millisecondsSinceEpoch}',
      receiptNumber: _generateReceiptNumber(transaction.id),
      transactionId: transaction.id,
      clientId: clientId,
      ownerId: ownerId,
      propertyId: transaction.propertyId,
      propertyTitle: transaction.propertyTitle ?? 'N/A',
      propertyAddress: transaction.propertyAddress ?? 'N/A',
      propertyLocation: propertyLocation,
      clientName: clientName,
      clientPhone: clientPhone,
      ownerName: ownerName,
      ownerPhone: ownerPhone,
      paymentMethod: transaction.paymentMethodLabel,
      amount: transaction.amount,
      currency: transaction.currency,
      transactionType: transaction.transactionTypeLabel,
      paymentDate: transaction.createdAt ?? DateTime.now(),
      generatedAt: DateTime.now(),
      notes: transaction.description,
    );
  }

  factory Receipt.fromJson(Map<String, dynamic> json) {
    return Receipt(
      id: json['id'] ?? '',
      receiptNumber: json['receipt_number'] ?? '',
      transactionId: _toInt(json['transaction_id']),
      clientId: _toInt(json['client_id']),
      ownerId: _toInt(json['owner_id']),
      propertyId: _toInt(json['property_id']),
      propertyTitle: json['property_title'] ?? 'N/A',
      propertyAddress: json['property_address'] ?? 'N/A',
      propertyLocation: json['property_location'] ?? '',
      clientName: json['client_name'] ?? 'N/A',
      clientPhone: json['client_phone'] ?? 'N/A',
      ownerName: json['owner_name'] ?? 'N/A',
      ownerPhone: json['owner_phone'] ?? 'N/A',
      paymentMethod: json['payment_method'] ?? 'T-Money',
      amount: _toDouble(json['amount']),
      currency: json['currency'] ?? 'XOF',
      transactionType: json['transaction_type'] ?? 'Loyer',
      paymentDate: json['payment_date'] != null 
          ? DateTime.tryParse(json['payment_date']) ?? DateTime.now()
          : DateTime.now(),
      generatedAt: json['generated_at'] != null 
          ? DateTime.tryParse(json['generated_at']) ?? DateTime.now()
          : DateTime.now(),
      notes: json['notes'],
    );
  }

  static String _generateReceiptNumber(int transactionId) {
    final now = DateTime.now();
    final year = now.year;
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    final random = (transactionId * 1000 + now.millisecond % 1000).toString().padLeft(4, '0');
    return 'RCP-$year$month$day-$random';
  }

  String get formattedAmount {
    return '${amount.toStringAsFixed(0)} $currency';
  }

  String get formattedPaymentDate {
    return '${paymentDate.day}/${paymentDate.month}/${paymentDate.year}';
  }

  String get formattedGeneratedAt {
    return '${generatedAt.day}/${generatedAt.month}/${generatedAt.year} ${generatedAt.hour.toString().padLeft(2, '0')}:${generatedAt.minute.toString().padLeft(2, '0')}';
  }

  String get paymentMethodIcon {
    switch (paymentMethod.toLowerCase()) {
      case 'tmoney':
        return '📱';
      case 'flooz':
        return '📲';
      case 'bank':
        return '🏦';
      case 'cash':
        return '💵';
      default:
        return '💳';
    }
  }
}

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

