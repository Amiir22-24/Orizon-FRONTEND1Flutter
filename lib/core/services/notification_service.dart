// lib/core/services/notification_service.dart
import '../models/notification.dart';
import 'api_service.dart';

class NotificationService {
  static Future<List<NotificationModel>> fetchNotifications() async {
    try {
      final response = await ApiService.get('/notifications');
      final List<dynamic> data = response.data['data'];
      return data.map((json) => NotificationModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch notifications: $e');
    }
  }

  static Future<List<NotificationModel>> fetchUnreadNotifications() async {
    try {
      final response = await ApiService.get('/notifications/unread');
      final List<dynamic> data = response.data['data'];
      return data.map((json) => NotificationModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch unread notifications: $e');
    }
  }

  static Future<void> markAsRead(int id) async {
    try {
      await ApiService.post('/notifications/$id/read');
    } catch (e) {
      throw Exception('Failed to mark notification as read: $e');
    }
  }

  static Future<void> markAllAsRead() async {
    try {
      await ApiService.post('/notifications/read-all');
    } catch (e) {
      throw Exception('Failed to mark all notifications as read: $e');
    }
  }

  static Future<void> deleteNotification(int id) async {
    try {
      await ApiService.delete('/notifications/$id');
    } catch (e) {
      throw Exception('Failed to delete notification: $e');
    }
  }
}
