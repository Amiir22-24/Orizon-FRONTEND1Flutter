/// Owner model for client section
/// Used to display owner information to clients
class Owner {
  final int id;
  final String matricule;
  final String? firstName;
  final String? lastName;
  final String? fullName;
  final String? phone;
  final String? email;
  final String? avatarUrl;
  final String ownerType; // 'individual', 'company'
  final String validationStatus; // 'pending', 'validated', 'rejected'
  final int totalProperties;
  final int occupiedProperties;
  
  Owner({
    required this.id,
    required this.matricule,
    this.firstName,
    this.lastName,
    this.fullName,
    this.phone,
    this.email,
    this.avatarUrl,
    this.ownerType = 'individual',
    this.validationStatus = 'validated',
    this.totalProperties = 0,
    this.occupiedProperties = 0,
  });

  /// Get display name (full name or company name)
  String get displayName {
    if (fullName != null && fullName!.isNotEmpty) {
      return fullName!;
    }
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    if (firstName != null) {
      return firstName!;
    }
    return matricule;
  }

  /// Get initials for avatar
  String get initials {
    if (fullName != null && fullName!.isNotEmpty) {
      final parts = fullName!.split(' ');
      if (parts.length >= 2) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      }
      return parts[0][0].toUpperCase();
    }
    if (firstName != null && firstName!.isNotEmpty) {
      if (lastName != null && lastName!.isNotEmpty) {
        return '${firstName![0]}${lastName![0]}'.toUpperCase();
      }
      return firstName![0].toUpperCase();
    }
    return matricule.substring(0, 2).toUpperCase();
  }

  /// Get validation status display
  String get validationStatusDisplay {
    switch (validationStatus) {
      case 'validated':
        return 'Validé';
      case 'pending':
        return 'En attente';
      case 'rejected':
        return 'Rejeté';
      default:
        return validationStatus;
    }
  }

  /// Check if owner is validated
  bool get isValidated => validationStatus == 'validated';

  /// Get properties available count
  int get availableProperties => totalProperties - occupiedProperties;

  factory Owner.fromJson(Map<String, dynamic> json) {
    return Owner(
      id: json['id'] ?? 0,
      matricule: json['matricule'] ?? json['owner_matricule'] ?? '',
      firstName: json['first_name'],
      lastName: json['last_name'],
      fullName: json['full_name'] ?? json['name'],
      phone: json['phone'] ?? json['owner_phone'],
      email: json['email'],
      avatarUrl: json['avatar_url'] ?? json['photo_url'],
      ownerType: json['owner_type'] ?? 'individual',
      validationStatus: json['validation_status'] ?? 'validated',
      totalProperties: json['total_properties'] ?? 0,
      occupiedProperties: json['occupied_properties'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'matricule': matricule,
      'first_name': firstName,
      'last_name': lastName,
      'full_name': fullName,
      'phone': phone,
      'email': email,
      'avatar_url': avatarUrl,
      'owner_type': ownerType,
      'validation_status': validationStatus,
      'total_properties': totalProperties,
      'occupied_properties': occupiedProperties,
    };
  }
}

