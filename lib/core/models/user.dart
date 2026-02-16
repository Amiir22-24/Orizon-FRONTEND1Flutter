// lib/core/models/user.dart
import 'agent_profile.dart';
import 'owner_profile.dart';

class User {
  final int id;
  final String? firstName;
  final String? lastName;
  final String? name; // Pour compatibilité
  final String email;
  final String? phone;
  final String? userType;
  final String? role; // Pour compatibilité
  final String? status; // Nouveau: 'active' | 'inactive' | 'pending' | 'banned'
  final String? address;
  final String? city;
  final String? region;
  final String? avatar;
  final String? token;
  final String? matricule; // Matricule du propriétaire
  final AgentProfile? agentProfile;
  final OwnerProfile? ownerProfile;
  final DateTime createdAt;
  // Champs de validation
  final String? validationNotes;
  final DateTime? validatedAt;

  User({
    required this.id,
    this.firstName,
    this.lastName,
    this.name,
    required this.email,
    this.phone,
    this.userType,
    this.role,
    this.status,
    this.address,
    this.city,
    this.region,
    this.avatar,
    this.token,
    this.matricule,
    this.agentProfile,
    this.ownerProfile,
    required this.createdAt,
    this.validationNotes,
    this.validatedAt,
  });

  // Nom complet
  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    return name ?? '';
  }

  // Status checks
  bool get isActive => status == 'active';
  bool get isInactive => status == 'inactive';
  bool get isPending => status == 'pending';
  bool get isBanned => status == 'banned';
  
  // Validation status checks - Amélioré pour agents et owners
  /// Vérifie si le compte est validé
  /// - Pour admin/user: toujours true
  /// - Pour agent: agentProfile.validationStatus == 'validated'
  /// - Pour owner: ownerProfile.validationStatus == 'validated'
  bool get isValidated {
    if (userType == 'admin' || userType == 'user' || role == 'admin') {
      return true;
    }
    if (userType == 'agent' || role == 'agent') {
      return agentProfile?.validationStatus == 'validated';
    }
    if (userType == 'owner' || role == 'owner') {
      return ownerProfile?.validationStatus == 'validated';
    }
    return status == 'active';
  }
  
  /// Vérifie si le compte est en attente de validation
  bool get isPendingValidation {
    if (userType == 'admin' || userType == 'user' || role == 'admin') {
      return false;
    }
    if (userType == 'agent' || role == 'agent') {
      return agentProfile?.validationStatus == 'pending';
    }
    if (userType == 'owner' || role == 'owner') {
      return ownerProfile?.validationStatus == 'pending';
    }
    return status == 'pending';
  }
  
  /// Vérifie si le compte a été rejeté
  bool get isRejected {
    if (userType == 'agent' || role == 'agent') {
      return agentProfile?.validationStatus == 'rejected';
    }
    if (userType == 'owner' || role == 'owner') {
      return ownerProfile?.validationStatus == 'rejected';
    }
    return status == 'rejected';
  }
  
  /// Retourne le message de validation selon le type d'utilisateur
  String get validationMessage {
    if (userType == 'agent' || role == 'agent') {
      final validationStatus = agentProfile?.validationStatus;
      if (validationStatus == 'pending') {
        return 'Votre compte agent est en attente de validation par l\'administrateur.';
      }
      if (validationStatus == 'rejected') {
        final notes = agentProfile?.validationNotes;
        if (notes != null && notes.isNotEmpty) {
          return 'Votre demande de validation a été rejetée: $notes';
        }
        return 'Votre demande de validation a été rejetée. Veuillez contacter l\'administrateur.';
      }
    }
    if (userType == 'owner' || role == 'owner') {
      final validationStatus = ownerProfile?.validationStatus;
      if (validationStatus == 'pending') {
        return 'Votre compte propriétaire est en attente de validation par l\'administrateur.';
      }
      if (validationStatus == 'rejected') {
        final notes = ownerProfile?.validationNotes;
        if (notes != null && notes.isNotEmpty) {
          return 'Votre demande de validation a été rejetée: $notes';
        }
        return 'Votre demande de validation a été rejetée. Veuillez contacter l\'administrateur.';
      }
    }
    return '';
  }
  
  bool get canLogin => isActive && (isAdmin || isAgent || isOwner);
  bool get isAccountValid => status == null || isActive;
  
  /// Peut créer des propriétés
  bool get canCreateProperty {
    if (userType == 'user') return false;
    if (userType == 'admin') return true;
    return isValidated;
  }
  
  /// Peut voir les commissions (agents seulement)
  bool get canViewCommissions => userType == 'agent' && isValidated;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      firstName: json['first_name'],
      lastName: json['last_name'],
      name: json['name'],
      email: json['email'] ?? '',
      phone: json['phone'],
      userType: json['user_type'],
      role: json['role'],
      status: json['status'],
      address: json['address'],
      city: json['city'],
      region: json['region'],
      avatar: json['avatar'],
      token: json['token'],
      matricule: json['matricule'],
      // Support both camelCase (agentProfile) and snake_case (agent_profile) from API
      agentProfile: (json['agentProfile'] ?? json['agent_profile']) != null 
          ? AgentProfile.fromJson((json['agentProfile'] ?? json['agent_profile'])) 
          : null,
      // Support both camelCase (ownerProfile) and snake_case (owner_profile) from API
      ownerProfile: (json['ownerProfile'] ?? json['owner_profile']) != null 
          ? OwnerProfile.fromJson((json['ownerProfile'] ?? json['owner_profile'])) 
          : null,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      validationNotes: json['validation_notes'],
      validatedAt: json['validated_at'] != null ? DateTime.parse(json['validated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'name': name,
      'email': email,
      'phone': phone,
      'user_type': userType,
      'role': role,
      'status': status,
      'address': address,
      'city': city,
      'region': region,
      'avatar': avatar,
      'token': token,
      'matricule': matricule,
      'agent_profile': agentProfile?.toJson(),
      'owner_profile': ownerProfile?.toJson(),
      'created_at': createdAt.toIso8601String(),
      'validation_notes': validationNotes,
      'validated_at': validatedAt?.toIso8601String(),
    };
  }

  bool get isAdmin => userType == 'admin' || role == 'admin';
  bool get isAgent => userType == 'agent' || role == 'agent';
  bool get isOwner => userType == 'owner' || role == 'owner';
}

