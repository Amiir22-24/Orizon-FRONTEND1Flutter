// lib/core/config/api_config.dart
class ApiConfig {
  // Configuration pour différents environnements
  static const environments = {
'development': 'http://localhost:8000/api',
    'emulator': 'http://10.0.2.2:8000/api/v1',
    'production': 'https://your-production-api.com/api/v1',
  };

  // Environnement actuel (changez selon vos besoins)
  static const currentEnvironment = 'development';

  static String get baseUrl => environments[currentEnvironment]!;
}