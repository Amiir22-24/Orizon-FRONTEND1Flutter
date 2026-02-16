// lib/core/services/storage_service.dart
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';

class StorageService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  // Save user
  Future<void> saveUser(User user) async {
    await _storage.write(key: 'user', value: jsonEncode(user.toJson()));
  }

  // Get user
  Future<User?> getUser() async {
    final userString = await _storage.read(key: 'user');
    if (userString == null) return null;

    try {
      final userMap = jsonDecode(userString) as Map<String, dynamic>;
      return User.fromJson(userMap);
    } catch (e) {
      return null;
    }
  }

  // Save token
  Future<void> saveToken(String token) async {
    await _storage.write(key: 'token', value: token);
  }

  // Get token
  Future<String?> getToken() async {
    return await _storage.read(key: 'token');
  }

  // Delete token
  Future<void> deleteToken() async {
    await _storage.delete(key: 'token');
  }

  // Clear all
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  // Save favorite properties
  Future<void> saveFavorites(List<int> favoriteIds) async {
    await _storage.write(key: 'favorites', value: jsonEncode(favoriteIds));
  }

  // Get favorite properties
  Future<List<int>> getFavorites() async {
    final favoritesString = await _storage.read(key: 'favorites');
    if (favoritesString == null) return [];

    try {
      final List<dynamic> favoritesList = jsonDecode(favoritesString);
      return favoritesList.map((e) => e as int).toList();
    } catch (e) {
      return [];
    }
  }

  // Save device token for notifications
  Future<void> saveDeviceToken(String token) async {
    await _storage.write(key: 'device_token', value: token);
  }

  // Get device token
  Future<String?> getDeviceToken() async {
    return await _storage.read(key: 'device_token');
  }
}

