// lib/core/models/payment_type.dart
//
// Payment Type Model
// Defines the different types of payments available in the app

import 'package:flutter/material.dart';

enum PaymentType {
  monthlyRent('monthly_rent', 'Loyer mensuel', Icons.calendar_month, Colors.blue),
  securityDeposit('security_deposit', 'Caution', Icons.security, Colors.orange),
  agencyFees('agency_fees', "Frais d'agence", Icons.handshake, Colors.purple);

  final String id;
  final String displayName;
  final IconData icon;
  final Color color;

  const PaymentType(this.id, this.displayName, this.icon, this.color);

  static PaymentType fromId(String id) {
    return values.firstWhere(
      (type) => type.id == id,
      orElse: () => monthlyRent,
    );
  }

  /// Get all payment types as a list
  static List<PaymentType> get all => values;

  /// Check if this payment type requires property selection
  bool get requiresProperty => true;

  /// Default amount for this payment type (can be overridden)
  double? get defaultAmount => null;
}

class PaymentTypeInfo {
  final PaymentType type;
  final String description;
  final String? helpText;

  const PaymentTypeInfo({
    required this.type,
    required this.description,
    this.helpText,
  });

  static List<PaymentTypeInfo> get allPaymentTypesWithInfo => [
    PaymentTypeInfo(
      type: PaymentType.monthlyRent,
      description: 'Paiement du loyer pour le mois en cours',
      helpText: 'Le loyer est dû le 1er de chaque mois',
    ),
    PaymentTypeInfo(
      type: PaymentType.securityDeposit,
      description: 'Caution要求 (généralement 1-3 mois de loyer)',
      helpText: 'Remboursable à la fin du bail sous réserve d\'inspection',
    ),
    PaymentTypeInfo(
      type: PaymentType.agencyFees,
      description: 'Frais de service pour la mise en relation',
      helpText: 'Frais uniques non remboursables',
    ),
  ];
}

