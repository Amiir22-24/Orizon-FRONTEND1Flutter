// lib/core/models/contract.dart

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

class Contract {
  final int id;
  final String contractNumber;
  final int propertyId;
  final int ownerId;
  final int tenantBuyerId;
  final int agentId;
  final String contractType;
  final double amount;
  final double deposit;
  final double commissionAmount;
  final DateTime startDate;
  final DateTime endDate;
  final String status;

  Contract({
    required this.id,
    required this.contractNumber,
    required this.propertyId,
    required this.ownerId,
    required this.tenantBuyerId,
    required this.agentId,
    required this.contractType,
    required this.amount,
    required this.deposit,
    required this.commissionAmount,
    required this.startDate,
    required this.endDate,
    required this.status,
  });

  factory Contract.fromJson(Map<String, dynamic> json) {
    return Contract(
      id: _toInt(json['id']),
      contractNumber: json['contract_number'] ?? '',
      propertyId: _toInt(json['property_id']),
      ownerId: _toInt(json['owner_id']),
      tenantBuyerId: _toInt(json['tenant_buyer_id']),
      agentId: _toInt(json['agent_id']),
      contractType: json['contract_type'] ?? '',
      amount: _toDouble(json['amount']),
      deposit: _toDouble(json['deposit']),
      commissionAmount: _toDouble(json['commission_amount']),
      startDate: json['start_date'] != null ? DateTime.parse(json['start_date']) : DateTime.now(),
      endDate: json['end_date'] != null ? DateTime.parse(json['end_date']) : DateTime.now(),
      status: json['status'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contract_number': contractNumber,
      'property_id': propertyId,
      'owner_id': ownerId,
      'tenant_buyer_id': tenantBuyerId,
      'agent_id': agentId,
      'contract_type': contractType,
      'amount': amount,
      'deposit': deposit,
      'commission_amount': commissionAmount,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'status': status,
    };
  }

  // Property title getter for compatibility (can be populated from API)
  String? get propertyTitle => null;
}
