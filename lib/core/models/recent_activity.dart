// lib/core/models/recent_activity.dart
class RecentActivity {
  final int id;
  final String type; // 'user_registration', 'property_validation', 'contract_signed', 'payment_received', etc.
  final String title;
  final String description;
  final String? userName;
  final String? userAvatar;
  final DateTime timestamp;

  RecentActivity({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    this.userName,
    this.userAvatar,
    required this.timestamp,
  });

  factory RecentActivity.fromJson(Map<String, dynamic> json) {
    return RecentActivity(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      userName: json['user_name'],
      userAvatar: json['user_avatar'],
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'description': description,
      'user_name': userName,
      'user_avatar': userAvatar,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
