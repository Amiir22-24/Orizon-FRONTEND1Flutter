import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../config/api_config.dart';

import 'storage_service.dart';

class ApiService {
  static String get baseUrl => ApiConfig.baseUrl;
  
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      contentType: 'application/json',
    ),
  );

  static final StorageService _storage = StorageService();
  
  static bool _isRefreshing = false;

  static void init() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.getToken();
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
          if (error.response?.statusCode == 401) {
            final path = error.requestOptions.path;
            if (!path.contains('/auth/') && !_isRefreshing) {
              _isRefreshing = true;
              
              try {
                final refreshResponse = await _dio.post('/auth/refresh', data: {});
                
                if (refreshResponse.statusCode == 200) {
                  final data = refreshResponse.data;
                  if (data['success']) {
                    final newToken = data['data']['token']?.toString() ?? '';
                    if (newToken.isNotEmpty) {
                      await _storage.saveToken(newToken);
                      
                      error.requestOptions.headers['Authorization'] = 'Bearer $newToken';
                      _isRefreshing = false;
                      return handler.resolve(await _dio.fetch(error.requestOptions));
                    }
                  }
                }
              } catch (e) {
              }
              
              _isRefreshing = false;
              
              await _storage.deleteToken();
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  static Dio get dio => _dio;

  static Future<Response> get(String endpoint, {Map<String, dynamic>? params}) async {
    return _dio.get(endpoint, queryParameters: params);
  }

  static Future<Response> post(String endpoint, {dynamic data}) async {
    return _dio.post(endpoint, data: data);
  }

  static Future<Response> put(String endpoint, {dynamic data}) async {
    return _dio.put(endpoint, data: data);
  }

  static Future<Response> delete(String endpoint) async {
    return _dio.delete(endpoint);
  }

  static Future<Response> upload(String endpoint, String filePath, String fieldName) async {
    final formData = FormData.fromMap({
      fieldName: await MultipartFile.fromFile(filePath),
    });
    return _dio.post(endpoint, data: formData);
  }

  static Future<Response> uploadProperty(String endpoint, Map<String, dynamic> data, List<XFile> photos) async {
    final formData = FormData();

    data.forEach((key, value) {
      if (value != null) {
        if (value is List) {
          for (var item in value) {
            formData.fields.add(MapEntry('${key}[]', item.toString()));
          }
        } else {
          formData.fields.add(MapEntry(key, value.toString()));
        }
      }
    });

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

