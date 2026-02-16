// lib/core/services/report_service.dart
import 'api_service.dart';
import '../models/user.dart';
import '../models/transaction.dart';
import '../models/occupancy_contract.dart';

class ReportService {
  // Generate user report
  Future<Map<String, dynamic>> generateUserReport(int userId) async {
    try {
      final response = await ApiService.get('/admin/reports/user/$userId');
      final data = response.data;
      
      if (data is Map<String, dynamic> && data['success'] == true) {
        return data['data'] as Map<String, dynamic>;
      }
      
      return {};
    } catch (e) {

      return {};
    }
  }

  // Generate agent report
  Future<Map<String, dynamic>> generateAgentReport(int agentId) async {
    try {
      final response = await ApiService.get('/admin/reports/agent/$agentId');
      final data = response.data;
      
      if (data is Map<String, dynamic> && data['success'] == true) {
        return data['data'] as Map<String, dynamic>;
      }
      
      return {};
    } catch (e) {

      return {};
    }
  }

  // Generate owner report
  Future<Map<String, dynamic>> generateOwnerReport(int ownerId) async {
    try {
      final response = await ApiService.get('/admin/reports/owner/$ownerId');
      final data = response.data;
      
      if (data is Map<String, dynamic> && data['success'] == true) {
        return data['data'] as Map<String, dynamic>;
      }
      
      return {};
    } catch (e) {

      return {};
    }
  }

  // Export report to PDF
  Future<String?> exportReport({
    required String type, // 'user', 'agent', 'owner'
    required int id,
    String format = 'pdf',
  }) async {
    try {
      final response = await ApiService.get('/admin/reports/export', params: {
        'type': type,
        'id': id,
        'format': format,
      });
      
      final data = response.data;
      
      if (data is Map<String, dynamic> && data['success'] == true) {
        return data['data']['url'] as String?;
      }
      
      return null;
    } catch (e) {

      return null;
    }
  }

  // Get user security report
  Future<Map<String, dynamic>> getUserSecurityReport(int userId) async {
    try {
      final response = await ApiService.get('/admin/reports/security/user/$userId');
      final data = response.data;
      
      if (data is Map<String, dynamic> && data['success'] == true) {
        return data['data'] as Map<String, dynamic>;
      }
      
      return {};
    } catch (e) {

      return {};
    }
  }

  // Get agent security report
  Future<Map<String, dynamic>> getAgentSecurityReport(int agentId) async {
    try {
      final response = await ApiService.get('/admin/reports/security/agent/$agentId');
      final data = response.data;
      
      if (data is Map<String, dynamic> && data['success'] == true) {
        return data['data'] as Map<String, dynamic>;
      }
      
      return {};
    } catch (e) {

      return {};
    }
  }

  // Get owner security report
  Future<Map<String, dynamic>> getOwnerSecurityReport(int ownerId) async {
    try {
      final response = await ApiService.get('/admin/reports/security/owner/$ownerId');
      final data = response.data;
      
      if (data is Map<String, dynamic> && data['success'] == true) {
        return data['data'] as Map<String, dynamic>;
      }
      
      return {};
    } catch (e) {

      return {};
    }
  }

  // Get monthly activity report
  Future<Map<String, dynamic>> getMonthlyActivityReport({
    required int userId,
    required String userType,
    int months = 12,
  }) async {
    try {
      final response = await ApiService.get('/admin/reports/activity', params: {
        'user_id': userId,
        'user_type': userType,
        'months': months,
      });
      
      final data = response.data;
      
      if (data is Map<String, dynamic> && data['success'] == true) {
        return data['data'] as Map<String, dynamic>;
      }
      
      return {};
    } catch (e) {

      return {};
    }
  }
}

// Data classes for report sections
class UserReportData {
  final User user;
  final List<Transaction> transactions;
  final List<OccupancyContract> contracts;
  final Map<String, dynamic> activityStats;
  final Map<String, dynamic> securityInfo;

  UserReportData({
    required this.user,
    required this.transactions,
    required this.contracts,
    required this.activityStats,
    required this.securityInfo,
  });
}

class AgentReportData {
  final User agent;
  final int totalProperties;
  final int activeContracts;
  final double totalCommission;
  final int clientCount;
  final Map<String, dynamic> performanceStats;
  final Map<String, dynamic> securityInfo;

  AgentReportData({
    required this.agent,
    required this.totalProperties,
    required this.activeContracts,
    required this.totalCommission,
    required this.clientCount,
    required this.performanceStats,
    required this.securityInfo,
  });
}

class OwnerReportData {
  final User owner;
  final int totalProperties;
  final int occupiedProperties;
  final double totalRevenue;
  final List<Transaction> transactions;
  final Map<String, dynamic> securityInfo;

  OwnerReportData({
    required this.owner,
    required this.totalProperties,
    required this.occupiedProperties,
    required this.totalRevenue,
    required this.transactions,
    required this.securityInfo,
  });
}

