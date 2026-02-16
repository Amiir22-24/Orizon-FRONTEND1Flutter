// lib/core/models/subscription.dart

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

class Subscription {
  final int id;
  final String name;
  final String description;
  final double price;
  final String duration;
  final String status;
  final DateTime createdAt;
  final DateTime? expiresAt;

  Subscription({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.duration,
    required this.status,
    required this.createdAt,
    this.expiresAt,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: _toInt(json['id']),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: _toDouble(json['price']),
      duration: json['duration'] ?? '',
      status: json['status'] ?? '',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
      expiresAt: json['expires_at'] != null ? DateTime.parse(json['expires_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'duration': duration,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'expires_at': expiresAt?.toIso8601String(),
    };
  }
}
