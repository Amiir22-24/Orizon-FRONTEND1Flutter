// lib/core/models/occupancy_request.dart
//
// Modèle pour les demandes d'occupation de propriétés
// Gère le cycle de vie: demande -> validation agent -> validation owner -> occupation

import 'package:intl/intl.dart';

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

class OccupancyRequest {
  final int id;
  final int propertyId;
  final int clientId;
  final int? agentId;
  final int? ownerId;
  final String status; // pending_agent, pending_owner, approved, rejected, cancelled
  final DateTime requestedAt;
  final DateTime? agentReviewedAt;
  final DateTime? ownerReviewedAt;
  final String? agentNotes;
  final String? ownerNotes;
  final String? rejectionReason;
  final String? contractUrl;
  
  // Info populated from API
  final String? clientName;
  final String? clientPhone;
  final String? clientEmail;
  final String? propertyTitle;
  final String? propertyAddress;
  final String? propertyCity;
  final double? propertyPrice;
  final String? agentName;
  final String? ownerName;

  OccupancyRequest({
    required this.id,
    required this.propertyId,
    required this.clientId,
    this.agentId,
    this.ownerId,
    required this.status,
    required this.requestedAt,
    this.agentReviewedAt,
    this.ownerReviewedAt,
    this.agentNotes,
    this.ownerNotes,
    this.rejectionReason,
    this.contractUrl,
    this.clientName,
    this.clientPhone,
    this.clientEmail,
    this.propertyTitle,
    this.propertyAddress,
    this.propertyCity,
    this.propertyPrice,
    this.agentName,
    this.ownerName,
  });

  factory OccupancyRequest.fromJson(Map<String, dynamic> json) {
    return OccupancyRequest(
      id: _toInt(json['id']),
      propertyId: _toInt(json['property_id']),
      clientId: _toInt(json['client_id']),
      agentId: json['agent_id'] != null ? _toInt(json['agent_id']) : null,
      ownerId: json['owner_id'] != null ? _toInt(json['owner_id']) : null,
      status: json['status'] ?? 'pending_agent',
      requestedAt: json['requested_at'] != null 
          ? DateTime.tryParse(json['requested_at']) ?? DateTime.now()
          : DateTime.now(),
      agentReviewedAt: json['agent_reviewed_at'] != null 
          ? DateTime.tryParse(json['agent_reviewed_at']) 
          : null,
      ownerReviewedAt: json['owner_reviewed_at'] != null 
          ? DateTime.tryParse(json['owner_reviewed_at']) 
          : null,
      agentNotes: json['agent_notes'],
      ownerNotes: json['owner_notes'],
      rejectionReason: json['rejection_reason'],
      contractUrl: json['contract_url'] ?? json['contract_file'],
      clientName: json['client'] != null 
          ? '${json['client']['first_name'] ?? ''} ${json['client']['last_name'] ?? ''}'.trim()
          : json['client_name'],
      clientPhone: json['client']?['phone'] ?? json['client_phone'],
      clientEmail: json['client']?['email'] ?? json['client_email'],
      propertyTitle: json['property']?['title'] ?? json['property_title'],
      propertyAddress: json['property']?['address'] ?? json['property_address'],
      propertyCity: json['property']?['city'] ?? json['property_city'],
      propertyPrice: json['property']?['price'] != null 
          ? double.tryParse(json['property']['price'].toString()) 
          : json['property_price'],
      agentName: json['agent'] != null 
          ? '${json['agent']['first_name'] ?? ''} ${json['agent']['last_name'] ?? ''}'.trim()
          : json['agent_name'],
      ownerName: json['owner'] != null 
          ? '${json['owner']['first_name'] ?? ''} ${json['owner']['last_name'] ?? ''}'.trim()
          : json['owner_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'property_id': propertyId,
      'client_id': clientId,
      if (agentId != null) 'agent_id': agentId,
      if (ownerId != null) 'owner_id': ownerId,
      'status': status,
      'requested_at': requestedAt.toIso8601String(),
      if (agentReviewedAt != null) 'agent_reviewed_at': agentReviewedAt!.toIso8601String(),
      if (ownerReviewedAt != null) 'owner_reviewed_at': ownerReviewedAt!.toIso8601String(),
      if (agentNotes != null) 'agent_notes': agentNotes,
      if (ownerNotes != null) 'owner_notes': ownerNotes,
      if (rejectionReason != null) 'rejection_reason': rejectionReason,
      if (contractUrl != null) 'contract_url': contractUrl,
    };
  }

  // Status helpers
  bool get isPendingAgent => status == 'pending_agent';
  bool get isPendingOwner => status == 'pending_owner';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isCancelled => status == 'cancelled';
  bool get isPending => isPendingAgent || isPendingOwner;
  
  String get statusLabel {
    switch (status) {
      case 'pending_agent':
        return 'En attente de validation Agent';
      case 'pending_owner':
        return 'En attente de validation Propriétaire';
      case 'approved':
        return 'Approuvée';
      case 'rejected':
        return 'Refusée';
      case 'cancelled':
        return 'Annulée';
      default:
        return status;
    }
  }

  String get formattedPrice {
    if (propertyPrice == null) return '';
    final format = NumberFormat('#,##0', 'fr_FR');
    return '${format.format(propertyPrice!)} XOF';
  }

  String get requestedAtFormatted {
    final format = DateFormat('dd/MM/yyyy à HH:mm', 'fr_FR');
    return format.format(requestedAt);
  }
}
