# TODO - Fix Web CORS + Route (Flutter Web)

## Status: En cours

Étapes:
- [ ] 1. api_config.dart → baseUrl='http://localhost:8000/api' (no /v1)
- [ ] 2. api_service.dart → remove withCredentials (CORS conflict)
- [ ] 3. Backend config/cors.php (créer)
- [ ] 4. Backend: cd BACKEND_IMPLEMENTATION && php artisan config:clear && php artisan serve
- [ ] 5. Flutter: flutter run -d chrome --web-hostname localhost --web-port 50901
- [ ] 6. Test login

**Backend CORS:**
```
'paths' => ['api/*', 'sanctum/csrf-cookie'],
'allowed_methods' => ['*'],
'allowed_origins' => ['http://localhost:*'],
'allowed_origins_patterns' => [],
'allowed_headers' => ['*'],
'exposed_headers' => [],
'max_age' => 0,
'supports_credentials' => false,
```


