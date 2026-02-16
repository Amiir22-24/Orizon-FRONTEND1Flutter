// lib/core/models/dashboard_stats.dart
class DashboardStats {
  // Statistiques Utilisateurs
  final int totalUsers;
  final int totalAdmins;
  final int totalAgents;
  final int totalOwners;
  final int totalClients;
  final int activeUsers;
  final int inactiveUsers;

  // Statistiques Propriétés
  final int totalProperties;
  final int pendingValidationProperties;
  final int validatedProperties;
  final int rejectedProperties;
  final int availableProperties;
  final int occupiedProperties;
  final int residentialProperties;
  final int commercialProperties;
  final int projectProperties;

  // Statistiques Contrats
  final int totalContracts;
  final int activeContracts;
  final int expiredContracts;
  final int terminatedContracts;

  // Statistiques Financières
  final double totalTransactions;
  final double monthlyTransactions;
  final double pendingPayments;
  final double totalCommissions;

  // Statistiques Demandes
  final int totalInquiries;
  final int pendingInquiries;
  final int contactedInquiries;
  final int acceptedInquiries;
  final int rejectedInquiries;

  // Validations en attente
  final int pendingAgentsValidation;
  final int pendingOwnersValidation;

  DashboardStats({
    required this.totalUsers,
    required this.totalAdmins,
    required this.totalAgents,
    required this.totalOwners,
    required this.totalClients,
    required this.activeUsers,
    required this.inactiveUsers,
    required this.totalProperties,
    required this.pendingValidationProperties,
    required this.validatedProperties,
    required this.rejectedProperties,
    required this.availableProperties,
    required this.occupiedProperties,
    required this.residentialProperties,
    required this.commercialProperties,
    required this.projectProperties,
    required this.totalContracts,
    required this.activeContracts,
    required this.expiredContracts,
    required this.terminatedContracts,
    required this.totalTransactions,
    required this.monthlyTransactions,
    required this.pendingPayments,
    required this.totalCommissions,
    required this.totalInquiries,
    required this.pendingInquiries,
    required this.contactedInquiries,
    required this.acceptedInquiries,
    required this.rejectedInquiries,
    required this.pendingAgentsValidation,
    required this.pendingOwnersValidation,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalUsers: json['users']['total'] ?? 0,
      totalAdmins: json['users']['admins'] ?? 0,
      totalAgents: json['users']['agents'] ?? 0,
      totalOwners: json['users']['owners'] ?? 0,
      totalClients: json['users']['users'] ?? 0,
      activeUsers: json['users']['active'] ?? 0,
      inactiveUsers: json['users']['inactive'] ?? 0,
      totalProperties: json['properties']['total'] ?? 0,
      pendingValidationProperties: json['properties']['pending_validation'] ?? 0,
      validatedProperties: json['properties']['validated'] ?? 0,
      rejectedProperties: json['properties']['rejected'] ?? 0,
      availableProperties: json['properties']['available'] ?? 0,
      occupiedProperties: json['properties']['occupied'] ?? 0,
      residentialProperties: json['properties']['residential'] ?? 0,
      commercialProperties: json['properties']['commercial'] ?? 0,
      projectProperties: json['properties']['project'] ?? 0,
      totalContracts: json['contracts']['total'] ?? 0,
      activeContracts: json['contracts']['active'] ?? 0,
      expiredContracts: json['contracts']['expired'] ?? 0,
      terminatedContracts: json['contracts']['terminated'] ?? 0,
      totalTransactions: (json['financial']['total_transactions'] ?? 0).toDouble(),
      monthlyTransactions: (json['financial']['monthly_transactions'] ?? 0).toDouble(),
      pendingPayments: (json['financial']['pending_payments'] ?? 0).toDouble(),
      totalCommissions: (json['financial']['total_commissions'] ?? 0).toDouble(),
      totalInquiries: json['inquiries']['total'] ?? 0,
      pendingInquiries: json['inquiries']['pending'] ?? 0,
      contactedInquiries: json['inquiries']['contacted'] ?? 0,
      acceptedInquiries: json['inquiries']['accepted'] ?? 0,
      rejectedInquiries: json['inquiries']['rejected'] ?? 0,
      pendingAgentsValidation: json['pending_validations']['agents'] ?? 0,
      pendingOwnersValidation: json['pending_validations']['owners'] ?? 0,
    );
  }
}
