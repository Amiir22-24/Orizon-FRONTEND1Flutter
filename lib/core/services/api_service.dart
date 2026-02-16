// lib/core/services/api_service.dart
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class ApiService {
  // Pour Android Emulator: utiliser 10.0.2.2 au lieu de localhost
  // Pour iOS Simulator: localhost fonctionne
static const String baseUrl = 'http://localhost:8000/api/v1';
  
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      contentType: 'application/json',
      // IMPORTANT pour CORS avec credentials:
      extra: {
        'withCredentials': true,
      },
    ),
  );

  static final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  // Flag pour éviter les boucles infinies de refresh
  static bool _isRefreshing = false;

  // Initialize Dio interceptors
  static void init() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: 'token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          options.headers['Accept'] = 'application/json';
          if (options.data is! FormData) {
            options.headers['Content-Type'] = 'application/json';
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          return handler.next(response);
        },
        onError: (DioException error, handler) async {
          // Gérer les erreurs 401 (Unauthorized)
          if (error.response?.statusCode == 401) {
            // Ne pas retenter pour les endpoints d'auth
            final path = error.requestOptions.path;
            if (!path.contains('/auth/') && !_isRefreshing) {
              _isRefreshing = true;
              
              try {
                // Tenter de rafraîchir le token
                final refreshResponse = await _dio.post('/auth/refresh', data: {});
                
                if (refreshResponse.statusCode == 200) {
                  final data = refreshResponse.data;
                  if (data['success']) {
                    final newToken = data['data']['token']?.toString() ?? '';
                    if (newToken.isNotEmpty) {
                      await _storage.write(key: 'token', value: newToken);
                      
                      // Refaire la requête originale avec le nouveau token
                      error.requestOptions.headers['Authorization'] = 'Bearer $newToken';
                      _isRefreshing = false;
                      return handler.resolve(await _dio.fetch(error.requestOptions));
                    }
                  }
                }
              } catch (e) {
                // Le refresh a échoué, on continue avec l'erreur
              }
              
              _isRefreshing = false;
              
              // Supprimer le token invalide
              await _storage.delete(key: 'token');
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  static Dio get dio => _dio;

  // Generic GET request
  static Future<Response> get(String endpoint, {Map<String, dynamic>? params}) async {
    return _dio.get(endpoint, queryParameters: params);
  }

  // Generic POST request
  static Future<Response> post(String endpoint, {dynamic data}) async {
    return _dio.post(endpoint, data: data);
  }

  // Generic PUT request
  static Future<Response> put(String endpoint, {dynamic data}) async {
    return _dio.put(endpoint, data: data);
  }

  // Generic DELETE request
  static Future<Response> delete(String endpoint) async {
    return _dio.delete(endpoint);
  }

  // Upload file
  static Future<Response> upload(String endpoint, String filePath, String fieldName) async {
    final formData = FormData.fromMap({
      fieldName: await MultipartFile.fromFile(filePath),
    });
    return _dio.post(endpoint, data: formData);
  }

  // Upload property with photos
  static Future<Response> uploadProperty(String endpoint, Map<String, dynamic> data, List<XFile> photos) async {
    final formData = FormData();

    // Add text fields
    data.forEach((key, value) {
      if (value != null) {
        formData.fields.add(MapEntry(key, value.toString()));
      }
    });

    // Add photos
    for (int i = 0; i < photos.length; i++) {
      final photo = photos[i];
      final fileName = 'photo_${i + 1}.${photo.name.split('.').last}';
      if (kIsWeb) {
        final bytes = await photo.readAsBytes();
        formData.files.add(MapEntry(
          'photos[]',
          MultipartFile.fromBytes(bytes, filename: fileName),
        ));
      } else {
        formData.files.add(MapEntry(
          'photos[]',
          await MultipartFile.fromFile(photo.path, filename: fileName),
        ));
      }
    }

    return _dio.post(endpoint, data: formData);
  }
}

