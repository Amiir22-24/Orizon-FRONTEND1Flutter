// lib/core/models/activity.dart
import 'package:intl/intl.dart';

/// Modèle pour les activités de la plateforme (flux d'activité Admin)
class Activity {
  final int id;
  final String type; // property_created, property_deleted, user_registered, etc.
  final String title;
  final String message;
  final Map<String, dynamic>? data;
  final int? userId;
  final String? userName;
  final String? userType;
  final int? propertyId;
  final String? propertyTitle;
  final int? transactionId;
  final int? conversationId;
  final DateTime createdAt;

  Activity({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.data,
    this.userId,
    this.userName,
    this.userType,
    this.propertyId,
    this.propertyTitle,
    this.transactionId,
    this.conversationId,
    required this.createdAt,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: _toInt(json['id']),
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      data: json['data'] as Map<String, dynamic>?,
      userId: _toInt(json['user_id']),
      userName: json['user_name'],
      userType: json['user_type'],
      propertyId: _toInt(json['property_id']),
      propertyTitle: json['property_title'],
      transactionId: _toInt(json['transaction_id']),
      conversationId: _toInt(json['conversation_id']),
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'message': message,
      if (data != null) 'data': data,
      'user_id': userId,
      'user_name': userName,
      'user_type': userType,
      'property_id': propertyId,
      'property_title': propertyTitle,
      'transaction_id': transactionId,
      'conversation_id': conversationId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get formattedDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final activityDay = DateTime(createdAt.year, createdAt.month, createdAt.day);

    if (activityDay == today) {
      return DateFormat('HH:mm').format(createdAt);
    } else if (activityDay == today.subtract(const Duration(days: 1))) {
      return 'Hier, ${DateFormat('HH:mm').format(createdAt)}';
    } else {
      return DateFormat('dd/MM/yyyy HH:mm').format(createdAt);
    }
  }

  String get icon {
    switch (type) {
      case 'property_created':
        return '🏠';
      case 'property_deleted':
        return '🗑️';
      case 'property_occupied':
        return '✅';
      case 'user_registered':
        return '👤';
      case 'transaction_completed':
        return '💰';
      case 'conversation_started':
        return '💬';
      case 'validation_completed':
        return '✓';
      default:
        return '📌';
    }
  }

  String getTypeLabel() {
    switch (type) {
      case 'property_created':
        return 'Création de propriété';
      case 'property_deleted':
        return 'Suppression de propriété';
      case 'property_occupied':
        return 'Occupation validée';
      case 'user_registered':
        return 'Nouvel utilisateur';
      case 'transaction_completed':
        return 'Transaction effectuée';
      case 'conversation_started':
        return 'Nouvelle conversation';
      case 'validation_completed':
        return 'Validation';
      default:
        return type;
    }
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value.split('.')[0]) ?? 0;
    }
    return 0;
  }
}

/// Statistiques pour les cartes du dashboard Admin
class AdminDashboardStats {
  final int totalProperties;
  final int availableProperties; // Pas encore occupées
  final int occupiedProperties;
  final int totalAgents;
  final int totalOwners;
  final int totalTransactions;
  final int totalUsers;

  AdminDashboardStats({
    required this.totalProperties,
    required this.availableProperties,
    required this.occupiedProperties,
    required this.totalAgents,
    required this.totalOwners,
    required this.totalTransactions,
    required this.totalUsers,
  });

  factory AdminDashboardStats.fromJson(Map<String, dynamic> json) {
    return AdminDashboardStats(
      totalProperties: _toInt(json['total_properties']),
      availableProperties: _toInt(json['available_properties']),
      occupiedProperties: _toInt(json['occupied_properties']),
      totalAgents: _toInt(json['total_agents']),
      totalOwners: _toInt(json['total_owners']),
      totalTransactions: _toInt(json['total_transactions']),
      totalUsers: _toInt(json['total_users']),
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }
}

/// Modèle pour le rapport d'utilisateur
class UserActivityReport {
  final int userId;
  final String userName;
  final String userEmail;
  final String userType;
  final DateTime? createdAt;
  final DateTime reportDate;
  final List<PropertyActivity> properties;
  final List<TransactionActivity> transactions;
  final List<ConversationActivity> conversations;
  final List<LoginActivity> loginHistory;

  UserActivityReport({
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userType,
    this.createdAt,
    required this.reportDate,
    this.properties = const [],
    this.transactions = const [],
    this.conversations = const [],
    this.loginHistory = const [],
  });

  factory UserActivityReport.fromJson(Map<String, dynamic> json) {
    return UserActivityReport(
      userId: _toInt(json['user_id']),
      userName: json['user_name'] ?? '',
      userEmail: json['user_email'] ?? '',
      userType: json['user_type'] ?? '',
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) 
          : null,
      reportDate: json['report_date'] != null 
          ? DateTime.tryParse(json['report_date']) ?? DateTime.now()
          : DateTime.now(),
      properties: (json['properties'] as List?)
          ?.map((e) => PropertyActivity.fromJson(e))
          .toList() ?? [],
      transactions: (json['transactions'] as List?)
          ?.map((e) => TransactionActivity.fromJson(e))
          .toList() ?? [],
      conversations: (json['conversations'] as List?)
          ?.map((e) => ConversationActivity.fromJson(e))
          .toList() ?? [],
      loginHistory: (json['login_history'] as List?)
          ?.map((e) => LoginActivity.fromJson(e))
          .toList() ?? [],
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return 0;
  }
}

class PropertyActivity {
  final int id;
  final String title;
  final String action; // created, updated, deleted
  final DateTime? createdAt;

  PropertyActivity({
    required this.id,
    required this.title,
    required this.action,
    this.createdAt,
  });

  factory PropertyActivity.fromJson(Map<String, dynamic> json) {
    return PropertyActivity(
      id: _toInt(json['id']),
      title: json['title'] ?? '',
      action: json['action'] ?? '',
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) 
          : null,
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return 0;
  }
}

class TransactionActivity {
  final int id;
  final String type;
  final double amount;
  final String status;
  final DateTime? createdAt;

  TransactionActivity({
    required this.id,
    required this.type,
    required this.amount,
    required this.status,
    this.createdAt,
  });

  factory TransactionActivity.fromJson(Map<String, dynamic> json) {
    return TransactionActivity(
      id: _toInt(json['id']),
      type: json['type'] ?? '',
      amount: _toDouble(json['amount']),
      status: json['status'] ?? '',
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) 
          : null,
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return 0;
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }
}

class ConversationActivity {
  final int id;
  final String propertyTitle;
  final String action; // started, ended
  final DateTime? createdAt;

  ConversationActivity({
    required this.id,
    required this.propertyTitle,
    required this.action,
    this.createdAt,
  });

  factory ConversationActivity.fromJson(Map<String, dynamic> json) {
    return ConversationActivity(
      id: _toInt(json['id']),
      propertyTitle: json['property_title'] ?? '',
      action: json['action'] ?? '',
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) 
          : null,
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return 0;
  }
}

class LoginActivity {
  final int id;
  final DateTime loginAt;
  final String? ipAddress;
  final String? device;

  LoginActivity({
    required this.id,
    required this.loginAt,
    this.ipAddress,
    this.device,
  });

  factory LoginActivity.fromJson(Map<String, dynamic> json) {
    return LoginActivity(
      id: _toInt(json['id']),
      loginAt: json['login_at'] != null 
          ? DateTime.tryParse(json['login_at']) ?? DateTime.now()
          : DateTime.now(),
      ipAddress: json['ip_address'],
      device: json['device'],
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return 0;
  }
}

