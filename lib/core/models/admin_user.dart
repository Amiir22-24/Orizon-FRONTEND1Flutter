// lib/core/models/admin_user.dart
class AdminUser {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String? avatar;
  final String userType; // 'admin'
  final String status; // 'active'
  final DateTime createdAt;

  AdminUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    this.avatar,
    required this.userType,
    required this.status,
    required this.createdAt,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: json['id'] ?? 0,
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      avatar: json['avatar'],
      userType: json['user_type'] ?? 'admin',
      status: json['status'] ?? 'active',
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'user_type': userType,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
