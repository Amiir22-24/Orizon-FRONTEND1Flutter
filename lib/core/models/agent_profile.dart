// lib/core/models/agent_profile.dart
class AgentProfile {
  final int id;
  final String registrationNumber; // Format: AGT-XXXX-XXX
  final String validationStatus; // 'pending', 'validated', 'rejected'
  final String? validationNotes;
  final DateTime? validatedAt;
  final int? validatedBy;
  final double commissionRate; // 75% par défaut
  final List<String> territories;

  AgentProfile({
    required this.id,
    required this.registrationNumber,
    required this.validationStatus,
    this.validationNotes,
    this.validatedAt,
    this.validatedBy,
    required this.commissionRate,
    required this.territories,
  });

  factory AgentProfile.fromJson(Map<String, dynamic> json) {
    // Handle commission_rate as either a number or a string (e.g., "75.00")
    dynamic commissionRateValue = json['commission_rate'];
    double commissionRate;
    if (commissionRateValue is double) {
      commissionRate = commissionRateValue;
    } else if (commissionRateValue is int) {
      commissionRate = commissionRateValue.toDouble();
    } else if (commissionRateValue is String) {
      commissionRate = double.tryParse(commissionRateValue) ?? 75.0;
    } else {
      commissionRate = 75.0;
    }
    
    return AgentProfile(
      id: json['id'] ?? 0,
      registrationNumber: json['registration_number'] ?? '',
      validationStatus: json['validation_status'] ?? 'pending',
      validationNotes: json['validation_notes'],
      validatedAt: json['validated_at'] != null ? DateTime.parse(json['validated_at']) : null,
      validatedBy: json['validated_by'],
      commissionRate: commissionRate,
      territories: List<String>.from(json['territories'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'registration_number': registrationNumber,
      'validation_status': validationStatus,
      'validation_notes': validationNotes,
      'validated_at': validatedAt?.toIso8601String(),
      'validated_by': validatedBy,
      'commission_rate': commissionRate,
      'territories': territories,
    };
  }
}
