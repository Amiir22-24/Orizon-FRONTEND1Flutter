// lib/core/models/transaction.dart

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

class Transaction {
  final int id;
  final int senderId;
  final int receiverId;
  final int propertyId;
  final int? contractId;
  final String transactionType; // 'rent', 'deposit', 'commission', 'refund'
  final double amount;
  final String currency;
  final String paymentMethod; // 'tmoney', 'flooz', 'bank', 'cash'
  final String status; // 'pending', 'completed', 'failed', 'cancelled'
  final String? transactionId;
  final String? ussdCode;
  final String? description;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? verifiedAt;
  final int? verifiedBy;
  
  // Related user info (populated from API)
  final String? senderName;
  final String? senderPhone;
  final String? senderEmail;
  final String? senderType; // 'user', 'agent', 'owner'
  final String? receiverName;
  final String? receiverPhone;
  final String? receiverEmail;
  final String? receiverType;
  
  // Property info
  final String? propertyTitle;
  final String? propertyAddress;

  Transaction({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.propertyId,
    this.contractId,
    required this.transactionType,
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    required this.status,
    this.transactionId,
    this.ussdCode,
    this.description,
    this.createdAt,
    this.updatedAt,
    this.verifiedAt,
    this.verifiedBy,
    this.senderName,
    this.senderPhone,
    this.senderEmail,
    this.senderType,
    this.receiverName,
    this.receiverPhone,
    this.receiverEmail,
    this.receiverType,
    this.propertyTitle,
    this.propertyAddress,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: _toInt(json['id']),
      senderId: _toInt(json['sender_id']),
      receiverId: _toInt(json['receiver_id']),
      propertyId: _toInt(json['property_id']),
      contractId: _toInt(json['contract_id']),
      transactionType: json['transaction_type'] ?? 'rent',
      amount: _toDouble(json['amount']),
      currency: json['currency'] ?? 'XOF',
      paymentMethod: json['payment_method'] ?? 'tmoney',
      status: json['status'] ?? 'pending',
      transactionId: json['transaction_id'],
      ussdCode: json['ussd_code'],
      description: json['description'],
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.tryParse(json['updated_at']) 
          : null,
      verifiedAt: json['verified_at'] != null 
          ? DateTime.tryParse(json['verified_at']) 
          : null,
      verifiedBy: _toInt(json['verified_by']),
      senderName: json['sender'] != null 
          ? '${json['sender']['first_name'] ?? ''} ${json['sender']['last_name'] ?? ''}'.trim()
          : json['sender_name'],
      senderPhone: json['sender']?['phone'] ?? json['sender_phone'],
      senderEmail: json['sender']?['email'] ?? json['sender_email'],
      senderType: json['sender']?['user_type'] ?? json['sender_type'],
      receiverName: json['receiver'] != null 
          ? '${json['receiver']['first_name'] ?? ''} ${json['receiver']['last_name'] ?? ''}'.trim()
          : json['receiver_name'],
      receiverPhone: json['receiver']?['phone'] ?? json['receiver_phone'],
      receiverEmail: json['receiver']?['email'] ?? json['receiver_email'],
      receiverType: json['receiver']?['user_type'] ?? json['receiver_type'],
      propertyTitle: json['property']?['title'] ?? json['property_title'],
      propertyAddress: json['property']?['address'] ?? json['property_address'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'property_id': propertyId,
      if (contractId != null) 'contract_id': contractId,
      'transaction_type': transactionType,
      'amount': amount,
      'currency': currency,
      'payment_method': paymentMethod,
      'status': status,
      if (transactionId != null) 'transaction_id': transactionId,
      if (ussdCode != null) 'ussd_code': ussdCode,
      if (description != null) 'description': description,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (verifiedAt != null) 'verified_at': verifiedAt!.toIso8601String(),
      if (verifiedBy != null) 'verified_by': verifiedBy,
    };
  }

  String get formattedAmount {
    return '${amount.toStringAsFixed(0)} $currency';
  }

  bool get isPending => status == 'pending';
  bool get isCompleted => status == 'completed';
  bool get isFailed => status == 'failed';
  bool get isCancelled => status == 'cancelled';
  bool get isVerified => verifiedAt != null;

  bool get isUserToOwner => senderType == 'user' && receiverType == 'owner';
  bool get isUserToAgent => senderType == 'user' && receiverType == 'agent';
  bool get isOwnerToPlatform => senderType == 'owner';

  String get transactionTypeLabel {
    switch (transactionType) {
      case 'rent':
        return 'Loyer';
      case 'deposit':
        return 'Dépôt de garantie';
      case 'commission':
        return 'Commission';
      case 'refund':
        return 'Remboursement';
      case 'subscription':
        return 'Abonnement';
      default:
        return transactionType;
    }
  }

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'En attente';
      case 'completed':
        return 'Terminé';
      case 'failed':
        return 'Échoué';
      case 'cancelled':
        return 'Annulé';
      default:
        return status;
    }
  }

  String get paymentMethodLabel {
    switch (paymentMethod) {
      case 'tmoney':
        return 'T-Money';
      case 'flooz':
        return 'Flooz';
      case 'bank':
        return 'Virement bancaire';
      case 'cash':
        return 'Espèces';
      default:
        return paymentMethod;
    }
  }

  String get formattedDate {
    if (createdAt != null) {
      return '${createdAt!.day}/${createdAt!.month}/${createdAt!.year} ${createdAt!.hour.toString().padLeft(2, '0')}:${createdAt!.minute.toString().padLeft(2, '0')}';
    }
    return 'N/A';
  }
}

// Summary statistics for transactions
class TransactionStats {
  final int totalTransactions;
  final int pendingTransactions;
  final int completedTransactions;
  final int failedTransactions;
  final double totalAmount;
  final double completedAmount;
  final double pendingAmount;

  TransactionStats({
    required this.totalTransactions,
    required this.pendingTransactions,
    required this.completedTransactions,
    required this.failedTransactions,
    required this.totalAmount,
    required this.completedAmount,
    required this.pendingAmount,
  });

  factory TransactionStats.fromJson(Map<String, dynamic> json) {
    return TransactionStats(
      totalTransactions: _toInt(json['total_transactions']),
      pendingTransactions: _toInt(json['pending_transactions']),
      completedTransactions: _toInt(json['completed_transactions']),
      failedTransactions: _toInt(json['failed_transactions']),
      totalAmount: _toDouble(json['total_amount']),
      completedAmount: _toDouble(json['completed_amount']),
      pendingAmount: _toDouble(json['pending_amount']),
    );
  }
}

