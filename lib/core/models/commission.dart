import 'package:flutter/material.dart';

/// Modèle Commission pour les agents
class Commission {
  final int id;
  final int propertyId;
  final String? propertyTitle;
  final String? propertyAddress;
  final String? propertyPhotoUrl;
  final int contractId;
  final String contractNumber;
  final double propertyPrice;
  final double commissionRate;
  final double commissionAmount;
  final String status; // pending, paid, cancelled
  final DateTime? createdAt;
  final DateTime? paidAt;
  final String? notes;

  Commission({
    required this.id,
    this.propertyId = 0,
    this.propertyTitle,
    this.propertyAddress,
    this.propertyPhotoUrl,
    this.contractId = 0,
    this.contractNumber = '',
    this.propertyPrice = 0,
    this.commissionRate = 0.75,
    this.commissionAmount = 0,
    this.status = 'pending',
    this.createdAt,
    this.paidAt,
    this.notes,
  });

  factory Commission.fromJson(Map<String, dynamic> json) {
    return Commission(
      id: json['id'] ?? 0,
      propertyId: json['property_id'] ?? 0,
      propertyTitle: json['property_title'],
      propertyAddress: json['property_address'],
      propertyPhotoUrl: json['property_photo_url'],
      contractId: json['contract_id'] ?? 0,
      contractNumber: json['contract_number'] ?? '',
      propertyPrice: _toDouble(json['property_price']),
      commissionRate: _toDouble(json['commission_rate'] ?? 0.75),
      commissionAmount: _toDouble(json['commission_amount']),
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      paidAt: json['paid_at'] != null ? DateTime.tryParse(json['paid_at']) : null,
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'property_id': propertyId,
      'property_title': propertyTitle,
      'property_address': propertyAddress,
      'property_photo_url': propertyPhotoUrl,
      'contract_id': contractId,
      'contract_number': contractNumber,
      'property_price': propertyPrice,
      'commission_rate': commissionRate,
      'commission_amount': commissionAmount,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'paid_at': paidAt?.toIso8601String(),
      'notes': notes,
    };
  }

  String get statusDisplay {
    switch (status) {
      case 'pending':
        return 'En attente';
      case 'paid':
        return 'Payée';
      case 'cancelled':
        return 'Annulée';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'paid':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed ?? 0.0;
    }
    return 0.0;
  }
}

/// Résumé des commissions pour l'agent
class CommissionSummary {
  final double totalEarnings;
  final double pendingAmount;
  final double paidAmount;
  final int totalCommissions;
  final int pendingCount;
  final int paidCount;
  final int cancelledCount;

  CommissionSummary({
    this.totalEarnings = 0,
    this.pendingAmount = 0,
    this.paidAmount = 0,
    this.totalCommissions = 0,
    this.pendingCount = 0,
    this.paidCount = 0,
    this.cancelledCount = 0,
  });

  factory CommissionSummary.fromJson(Map<String, dynamic> json) {
    return CommissionSummary(
      totalEarnings: _toDouble(json['total_earnings']),
      pendingAmount: _toDouble(json['pending_amount']),
      paidAmount: _toDouble(json['paid_amount']),
      totalCommissions: json['total_commissions'] ?? 0,
      pendingCount: json['pending_count'] ?? 0,
      paidCount: json['paid_count'] ?? 0,
      cancelledCount: json['cancelled_count'] ?? 0,
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed ?? 0.0;
    }
    return 0.0;
  }
}

