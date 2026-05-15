// lib/core/models/occupancy_contract.dart

class OccupancyContract {
final int id;
  final String? contractNumber;
  final int propertyId;
  final int clientId;
  final int ownerId;
  final int? agentId;
  final DateTime startDate;
  final DateTime? endDate;
  final String? contractUrl;
  final String status;
  final double amount;
  final String paymentMethod;
  final DateTime? createdAt;
  
  // Additional info from API - Client
  final String? clientName;
  final String? clientPhone;
  final String? clientEmail;
  
  // Additional info from API - Owner
  final String? ownerName;
  final String? ownerPhone;
  final String? ownerEmail;
  
  // Additional info from API - Property
  final String? propertyTitle;
  final String? propertyAddress;
  final String? propertyCity;
  final String? propertyRegion;
  final String? propertyType;

OccupancyContract({
    required this.id,
    this.contractNumber,
    required this.propertyId,
    required this.clientId,
    required this.ownerId,
    this.agentId,
    required this.startDate,
    this.endDate,
    this.contractUrl,
    required this.status,
    required this.amount,
    required this.paymentMethod,
    this.createdAt,
    this.clientName,
    this.clientPhone,
    this.clientEmail,
    this.ownerName,
    this.ownerPhone,
    this.ownerEmail,
    this.propertyTitle,
    this.propertyAddress,
    this.propertyCity,
    this.propertyRegion,
    this.propertyType,
  });

  factory OccupancyContract.fromJson(Map<String, dynamic> json) {
    return OccupancyContract(
id: json['id'] ?? 0,
      contractNumber: json['contract_number'] ?? '',
      propertyId: json['property_id'] ?? 0,
      clientId: json['client_id'] ?? 0,
      ownerId: json['owner_id'] ?? 0,
      agentId: json['agent_id'],
      startDate: json['start_date'] != null 
          ? DateTime.tryParse(json['start_date']) ?? DateTime.now()
          : DateTime.now(),
      endDate: json['end_date'] != null 
          ? DateTime.tryParse(json['end_date'])
          : null,
      contractUrl: json['contract_url'],
      status: json['status'] ?? 'active',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0,
      paymentMethod: json['payment_method'] ?? 'tmoney',
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at'])
          : null,
      clientName: json['client'] != null 
          ? '${json['client']['first_name'] ?? ''} ${json['client']['last_name'] ?? ''}'.trim()
          : json['client_name'],
      clientPhone: json['client']?['phone'] ?? json['client_phone'],
      clientEmail: json['client']?['email'] ?? json['client_email'],
      ownerName: json['owner'] != null 
          ? '${json['owner']['first_name'] ?? ''} ${json['owner']['last_name'] ?? ''}'.trim()
          : json['owner_name'],
      ownerPhone: json['owner']?['phone'] ?? json['owner_phone'],
      ownerEmail: json['owner']?['email'] ?? json['owner_email'],
      propertyTitle: json['property']?['title'] ?? json['property_title'],
      propertyAddress: json['property']?['address'] ?? json['property_address'],
      propertyCity: json['property']?['city'] ?? json['property_city'],
      propertyRegion: json['property']?['region'] ?? json['property_region'],
      propertyType: json['property']?['type'] ?? json['property_type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
'contract_number': contractNumber ?? '',
      'property_id': propertyId,
      'client_id': clientId,
      'owner_id': ownerId,
      if (agentId != null) 'agent_id': agentId,
      'start_date': startDate.toIso8601String(),
      if (endDate != null) 'end_date': endDate!.toIso8601String(),
      if (contractUrl != null) 'contract_url': contractUrl,
      'status': status,
      'amount': amount,
      'payment_method': paymentMethod,
    };
  }

  String get formattedAmount {
    return '${amount.toStringAsFixed(0)} XOF';
  }

  bool get isActive => status == 'active';

  bool get isExpired => status == 'expired';

  bool get isPending => status == 'pending';
  
  String get propertyLocation {
    final parts = [propertyAddress, propertyCity, propertyRegion].where((p) => p != null && p.isNotEmpty);
    return parts.join(', ');
  }
}
