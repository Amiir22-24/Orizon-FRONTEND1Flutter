# TODO Seeders pour visualisation sections
🎉 TOUS SEEDERS TERMINÉS!
- Admin ID=1: admin@ori.com / password123
- Agent ID=2: agent@ori.com / password123 (matricule AGT-2025-000001)
- Owner ID=3: owner@ori.com / password123 (PROP-2025-000001)
- Client ID=4: client@ori.com / password123
- Properties IDs 1-5 (1=featured rent, 2=pending sale, etc.)
- Occupancy Request1/Contract1 (Property1)
- Conversation1 + 5 messages (Agent2-Client4)
- Sub1/Payment1/Transaction1/Commission1/Receipt1 (Agent2)
- Notifications mix read/unread

**Exécuter:**
```
cd BACKEND_IMPLEMENTATION
cp -r ../laravel_models/*.php app/Models/
cp -r ../laravel_migrations/*.php database/migrations/
composer dump-autoload
php artisan migrate:fresh --seed
```

Puis test API: php artisan serve, login users, voir sections avec ces IDs fixes!


