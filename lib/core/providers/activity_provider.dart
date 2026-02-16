// lib/core/providers/activity_provider.dart
import 'package:flutter/material.dart';
import '../models/activity.dart';
import '../services/activity_service.dart';

class ActivityProvider with ChangeNotifier {
  final ActivityService _activityService = ActivityService();

  List<Activity> _activities = [];
  Map<String, List<Activity>> _activitiesByDate = {};
  AdminDashboardStats? _dashboardStats;
  
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;

  // Pagination
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isSearching = false;
  String? _searchQuery;

  List<Activity> get activities => _activities;
  Map<String, List<Activity>> get activitiesByDate => _activitiesByDate;
  AdminDashboardStats? get dashboardStats => _dashboardStats;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  bool get isSearching => _isSearching;
  String? get searchQuery => _searchQuery;

  /// Fetch all activities
  Future<void> fetchActivities({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
    }

    if (_isLoading || (!_hasMore && !refresh)) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newActivities = await _activityService.getActivities(page: _currentPage);

      if (refresh) {
        _activities = newActivities;
      } else {
        _activities.addAll(newActivities);
      }

      _hasMore = newActivities.length >= 30;
      _currentPage++;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load more activities (pagination)
  Future<void> loadMoreActivities() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final newActivities = await _activityService.getActivities(page: _currentPage);
      _activities.addAll(newActivities);
      _hasMore = newActivities.length >= 30;
      _currentPage++;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Fetch activities grouped by date
  Future<void> fetchActivitiesByDate({int days = 7}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _activitiesByDate = await _activityService.getActivitiesByDate(days: days);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch dashboard statistics
  Future<void> fetchDashboardStats() async {
    try {
      _dashboardStats = await _activityService.getDashboardStats();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  /// Search conversations for admin
  Future<List<dynamic>> searchConversations({
    required String query,
    String? type,
  }) async {
    _isSearching = true;
    _searchQuery = query;
    notifyListeners();

    try {
      final results = await _activityService.searchConversations(
        query: query,
        type: type,
      );
      return results;
    } catch (e) {
      _errorMessage = e.toString();
      return [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  /// Fetch properties sorted by date (newest first)
  Future<List<dynamic>> fetchPropertiesByDate({String? status}) async {
    try {
      return await _activityService.getPropertiesByDate(status: status);
    } catch (e) {
      _errorMessage = e.toString();
      return [];
    }
  }

  /// Generate user report
  Future<Map<String, dynamic>> generateUserReport(int userId) async {
    try {
      final result = await _activityService.generateUserReport(userId);
      return result;
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Get user activities for report
  Future<UserActivityReport> getUserActivities(int userId) async {
    try {
      return await _activityService.getUserActivities(userId);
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

  /// Get user detail with all info
  Future<Map<String, dynamic>> getUserDetail(int userId) async {
    try {
      return await _activityService.getUserDetail(userId);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Refresh all data
  Future<void> refreshAll() async {
    await Future.wait([
      fetchActivities(refresh: true),
      fetchDashboardStats(),
    ]);
  }
}

