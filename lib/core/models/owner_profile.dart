// lib/core/models/owner_profile.dart
class OwnerProfile {
  final int id;
  final String ownerType; // 'individual', 'company'
  final String validationStatus; // 'pending', 'validated', 'rejected'
  final String? validationNotes;
  final DateTime? validatedAt;
  final int? validatedBy;

  OwnerProfile({
    required this.id,
    required this.ownerType,
    required this.validationStatus,
    this.validationNotes,
    this.validatedAt,
    this.validatedBy,
  });

  factory OwnerProfile.fromJson(Map<String, dynamic> json) {
    return OwnerProfile(
      id: json['id'] ?? 0,
      ownerType: json['owner_type'] ?? 'individual',
      validationStatus: json['validation_status'] ?? 'pending',
      validationNotes: json['validation_notes'],
      validatedAt: json['validated_at'] != null ? DateTime.parse(json['validated_at']) : null,
      validatedBy: json['validated_by'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_type': ownerType,
      'validation_status': validationStatus,
      'validation_notes': validationNotes,
      'validated_at': validatedAt?.toIso8601String(),
      'validated_by': validatedBy,
    };
  }
}
