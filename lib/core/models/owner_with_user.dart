// lib/core/models/owner_with_user.dart

class OwnerWithUser {
  final int id;
  final int userId;
  final String ownerType;
  final String validationStatus;
  final DateTime? createdAt;
  // User info
  final String firstName;
  final String lastName;
  final String? email;
  final String? phone;

  OwnerWithUser({
    required this.id,
    required this.userId,
    required this.ownerType,
    required this.validationStatus,
    this.createdAt,
    required this.firstName,
    required this.lastName,
    this.email,
    this.phone,
  });

  factory OwnerWithUser.fromJson(Map<String, dynamic> json) {
    // Try to get user data from nested 'user' object or directly
    Map<String, dynamic>? userData;
    
    if (json['user'] != null && json['user'] is Map<String, dynamic>) {
      userData = json['user'] as Map<String, dynamic>;
    } else {
      // Try to extract user fields directly
      userData = {
        'first_name': json['first_name'] ?? json['owner']?['first_name'],
        'last_name': json['last_name'] ?? json['owner']?['last_name'],
        'email': json['email'] ?? json['owner']?['email'],
        'phone': json['phone'] ?? json['owner']?['phone'],
      };
    }

    return OwnerWithUser(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? json['id'] ?? 0,
      ownerType: json['owner_type'] ?? 'individual',
      validationStatus: json['validation_status'] ?? 'pending',
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) 
          : null,
      firstName: userData['first_name'] ?? '',
      lastName: userData['last_name'] ?? '',
      email: userData['email'],
      phone: userData['phone'],
    );
  }

  String get fullName => '$firstName $lastName'.trim();
}

