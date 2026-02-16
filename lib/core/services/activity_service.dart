// lib/core/services/activity_service.dart
import 'api_service.dart';
import '../models/activity.dart';

class ActivityService {
  /// Fetch all platform activities for admin
  Future<List<Activity>> getActivities({
    String? type,
    int page = 1,
    int perPage = 30,
  }) async {
    try {
      final response = await ApiService.get('/admin/activities', params: {
        if (type != null) 'type': type,
        'page': page,
        'per_page': perPage,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          try {
            final dataMap = data['data'] as Map<String, dynamic>;
            if (dataMap['data'] is List) {
              final activitiesList = dataMap['data'] as List;
              return activitiesList
                  .where((json) => json != null && json is Map<String, dynamic>)
                  .map((json) => Activity.fromJson(json as Map<String, dynamic>))
                  .toList();
            }
          } catch (e) {
            // Fallback
          }
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  /// Get activities grouped by date
  Future<Map<String, List<Activity>>> getActivitiesByDate({
    int days = 7,
  }) async {
    try {
      final response = await ApiService.get('/admin/activities', params: {
        'group_by': 'date',
        'days': days,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final Map<String, List<Activity>> grouped = {};
          final dataMap = data['data'] as Map<String, dynamic>;
          
          dataMap.forEach((date, activities) {
            if (activities is List) {
              grouped[date] = activities
                  .where((json) => json != null && json is Map<String, dynamic>)
                  .map((json) => Activity.fromJson(json as Map<String, dynamic>))
                  .toList();
            }
          });
          
          return grouped;
        }
      }

      return {};
    } catch (e) {
      return {};
    }
  }

  /// Generate PDF report for a user
  Future<Map<String, dynamic>> generateUserReport(int userId) async {
    try {
      final response = await ApiService.get('/admin/users/$userId/report');
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return {
            'success': true,
            'report_url': data['report_url'],
            'pdf_data': data['pdf_data'],
          };
        }
      }
      
      return {'success': false, 'message': 'Failed to generate report'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Get user activities for report
  Future<UserActivityReport> getUserActivities(int userId) async {
    try {
      final response = await ApiService.get('/admin/users/$userId/activities');
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return UserActivityReport.fromJson(data['data']);
        }
      }
      
      return UserActivityReport(
        userId: userId,
        userName: '',
        userEmail: '',
        userType: '',
        reportDate: DateTime.now(),
      );
    } catch (e) {
      return UserActivityReport(
        userId: userId,
        userName: '',
        userEmail: '',
        userType: '',
        reportDate: DateTime.now(),
      );
    }
  }

  /// Get user detail with profile info
  Future<Map<String, dynamic>> getUserDetail(int userId) async {
    try {
      final response = await ApiService.get('/admin/users/$userId');
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return {
            'success': true,
            'user': data['data']['user'],
            'properties': data['data']['properties'] ?? [],
            'transactions': data['data']['transactions'] ?? [],
            'conversations': data['data']['conversations'] ?? [],
          };
        }
      }
      
      return {'success': false};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Get dashboard statistics
  Future<AdminDashboardStats> getDashboardStats() async {
    try {
      final response = await ApiService.get('/admin/dashboard/stats');
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return AdminDashboardStats.fromJson(data['data']);
        }
      }
      
      return AdminDashboardStats(
        totalProperties: 0,
        availableProperties: 0,
        occupiedProperties: 0,
        totalAgents: 0,
        totalOwners: 0,
        totalTransactions: 0,
        totalUsers: 0,
      );
    } catch (e) {
      return AdminDashboardStats(
        totalProperties: 0,
        availableProperties: 0,
        occupiedProperties: 0,
        totalAgents: 0,
        totalOwners: 0,
        totalTransactions: 0,
        totalUsers: 0,
      );
    }
  }

  /// Search conversations for admin
  Future<List<dynamic>> searchConversations({
    String? query,
    String? type, // 'user_agent' or 'user_owner'
  }) async {
    try {
      final response = await ApiService.get('/admin/conversations/search', params: {
        if (query != null) 'q': query,
        if (type != null) 'type': type,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final dataList = data['data'] as List;
          return dataList
              .where((json) => json != null && json is Map<String, dynamic>)
              .toList();
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  /// Get properties sorted by date (newest first)
  Future<List<dynamic>> getPropertiesByDate({
    String? status,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final response = await ApiService.get('/admin/properties', params: {
        'sort': 'created_at',
        'order': 'desc',
        'status': status,
        'page': page,
        'per_page': perPage,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          try {
            final dataMap = data['data'] as Map<String, dynamic>;
            if (dataMap['data'] is List) {
              return List<dynamic>.from(dataMap['data']);
            }
          } catch (e) {
            // Fallback
          }
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }
}

