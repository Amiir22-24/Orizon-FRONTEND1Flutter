// lib/core/models/property_viewing.dart
import 'user.dart';
import 'property.dart';

class PropertyViewing {
  final int id;
  final int propertyId;
  final int userId;
  final int? agentId;
  final Property? property;
  final User? user;
  final DateTime scheduledAt;
  final String status; // 'scheduled', 'pending', 'completed', 'cancelled', 'no_show'
  final String? notes;
  final String? feedback;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PropertyViewing({
    required this.id,
    required this.propertyId,
    required this.userId,
    this.agentId,
    this.property,
    this.user,
    required this.scheduledAt,
    required this.status,
    this.notes,
    this.feedback,
    this.createdAt,
    this.updatedAt,
  });

  factory PropertyViewing.fromJson(Map<String, dynamic> json) {
    return PropertyViewing(
      id: json['id'] ?? 0,
      propertyId: json['property_id'] ?? 0,
      userId: json['user_id'] ?? 0,
      agentId: json['agent_id'],
      property: json['property'] != null ? Property.fromJson(json['property']) : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      scheduledAt: DateTime.parse(json['scheduled_at'] ?? DateTime.now().toIso8601String()),
      status: json['status'] ?? 'scheduled',
      notes: json['notes'],
      feedback: json['feedback'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'property_id': propertyId,
      'user_id': userId,
      'agent_id': agentId,
      'property': property?.toJson(),
      'user': user?.toJson(),
      'scheduled_at': scheduledAt.toIso8601String(),
      'status': status,
      'notes': notes,
      'feedback': feedback,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
