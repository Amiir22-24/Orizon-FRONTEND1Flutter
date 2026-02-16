import 'dart:async';
import 'api_service.dart';

class SubscriptionService {
  Future<List<Map<String, dynamic>>> getSubscriptions({String? status, int page = 1}) async {
    try {
      final response = await ApiService.get('/subscriptions', params: {
        if (status != null) 'status': status,
        'page': page,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> getSubscriptionById(int subscriptionId) async {
    try {
      final response = await ApiService.get('/subscriptions/$subscriptionId');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return data['data'];
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>> createSubscription(Map<String, dynamic> data) async {
    try {
      final response = await ApiService.post('/subscriptions', data: data);

      if (response.statusCode == 201) {
        final responseData = response.data;
        return {
          'success': responseData['success'] ?? false,
          'message': responseData['message'],
          'data': responseData['data'],
        };
      }

      return {'success': false, 'message': 'Erreur lors de la creation'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> renewSubscription(int subscriptionId) async {
    try {
      final response = await ApiService.post('/subscriptions/$subscriptionId/renew');

      if (response.statusCode == 200) {
        final data = response.data;
        return {
          'success': data['success'] ?? false,
          'message': data['message'],
          'data': data['data'],
        };
      }

      return {'success': false, 'message': 'Erreur lors du renouvellement'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> cancelSubscription(int subscriptionId) async {
    try {
      final response = await ApiService.post('/subscriptions/$subscriptionId/cancel');

      if (response.statusCode == 200) {
        final data = response.data;
        return {
          'success': data['success'] ?? false,
          'message': data['message'],
        };
      }

      return {'success': false, 'message': 'Erreur lors de l\'annulation'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<List<Map<String, dynamic>>> getSubscriptionPlans() async {
    try {
      final response = await ApiService.get('/subscriptions/plans');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> getSubscriptionStatistics(int subscriptionId) async {
    try {
      final response = await ApiService.get('/subscriptions/$subscriptionId/statistics');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success']) {
          return data['data'];
        }
      }

      return {};
    } catch (e) {
      return {};
    }
  }
}
