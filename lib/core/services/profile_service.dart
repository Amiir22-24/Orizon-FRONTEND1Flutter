import 'api_service.dart';
import 'package:dio/dio.dart';

class ProfileService {
  /// Update agent profile - PUT /profiles/agent
  /// Required: commission_rate (decimal 0-50)
  /// Optional: phone, validation_status (admin only)
  Future<Map<String, dynamic>> updateAgentProfile({
    required double commissionRate,
    String? phone,
    String? validationStatus,
    String? validationNotes,
  }) async {
    try {
      final data = <String, dynamic>{
        'commission_rate': commissionRate,
        if (phone != null) 'phone': phone,
        if (validationStatus != null) 'validation_status': validationStatus,
        if (validationNotes != null) 'validation_notes': validationNotes,
      };

      final response = await ApiService.put('/profiles/agent', data: data);
      return response.data;
    } catch (e) {
      throw Exception('Erreur mise à jour profil agent: $e');
    }
  }

  /// Fetch current agent profile - GET /profiles/agent (if backend supports)
  Future<Map<String, dynamic>> fetchAgentProfile() async {
    try {
      final response = await ApiService.get('/profiles/agent');
      return response.data;
    } catch (e) {
      // Fallback to auth user.agentProfile
      throw Exception('Erreur chargement profil: $e');
    }
  }
}
