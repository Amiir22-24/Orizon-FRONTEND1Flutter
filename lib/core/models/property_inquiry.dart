// lib/core/models/property_inquiry.dart
import 'user.dart';
import 'property.dart';

class PropertyInquiry {
  final int id;
  final int propertyId;
  final int? userId;
  final int? agentId;
  final Property? property;
  final User? user;
  final String name;
  final String email;
  final String phone;
  final String message;
  final String status; // 'pending', 'contacted', 'accepted', 'rejected', 'property_taken'
  final String? notes;
  final int? processedBy;
  final DateTime? processedAt;
  final DateTime createdAt;

  PropertyInquiry({
    required this.id,
    required this.propertyId,
    this.userId,
    this.agentId,
    this.property,
    this.user,
    required this.name,
    required this.email,
    required this.phone,
    required this.message,
    required this.status,
    this.notes,
    this.processedBy,
    this.processedAt,
    required this.createdAt,
  });

  factory PropertyInquiry.fromJson(Map<String, dynamic> json) {
    return PropertyInquiry(
      id: json['id'] ?? 0,
      propertyId: json['property_id'] ?? 0,
      userId: json['user_id'],
      agentId: json['agent_id'],
      property: json['property'] != null ? Property.fromJson(json['property']) : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      message: json['message'] ?? '',
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      processedBy: json['processed_by'],
      processedAt: json['processed_at'] != null ? DateTime.parse(json['processed_at']) : null,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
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
      'name': name,
      'email': email,
      'phone': phone,
      'message': message,
      'status': status,
      'notes': notes,
      'processed_by': processedBy,
      'processed_at': processedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
