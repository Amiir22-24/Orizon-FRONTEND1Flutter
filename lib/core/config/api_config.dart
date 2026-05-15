// lib/core/config/api_config.dart
class ApiConfig {
  // Configuration pour différents environnements
  static const environments = {
    'development': 'http://localhost:8000/api',
    // Ton tunnel ngrok pour les tests locaux rapides
    'emulator': 'https://taste-matchbook-gutless.ngrok-free.dev/api',
    // Ton URL Render officielle (sans oublier le /api à la fin)
    'production': 'https://ori-immo.onrender.com/api',
  };

  // Bascule ici sur 'production' pour tester ton app en conditions réelles
  static const currentEnvironment = 'production';

  static String get baseUrl => environments[currentEnvironment]!;
}