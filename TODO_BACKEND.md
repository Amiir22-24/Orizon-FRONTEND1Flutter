# TODO_BACKEND.md - IMPLÉMENTATION LARAVEL ORIZON ✅

## 🚀 PHASE 1: SETUP (30min)
- [ ] `composer create-project laravel/laravel orizon-backend`
- [ ] `cd orizon-backend & composer require tymon/jwt-auth intervention/image stripe/stripe-php spatie/laravel-permission`
- [ ] `php artisan jwt:secret`
- [ ] Copier TOUTES les migrations ci-dessous
- [ ] `php artisan migrate:fresh --seed`

## 🗄️ PHASE 2: MIGRATIONS (Créer 10 fichiers)
```
[X] 000001_create_users_table.php (avec matricule, user_type, status)
[X] 000002_create_properties_table.php (TOUS les champs Property model)
[ ] 000003_create_agent_profiles_table.php
[ ] 000004_create_owner_profiles_table.php
[ ] 000005_create_notifications_table.php
[ ] 000006_create_transactions_table.php
[ ] 000007_create_occupancy_requests_table.php
[ ] 000008_create_occupancy_contracts_table.php
[ ] 000009_create_commissions_table.php
[ ] 000010_create_activities_table.php
```

## 🏗️ PHASE 3: MODÈLES + RELATIONS (12 fichiers)
```
[X] User.php (JWTSubject, agentProfile, ownerProfile, isAdmin/isAgent)
[X] Property.php (relationships, star_rating boot)
[ ] AgentProfile.php
[ ] OwnerProfile.php
[ ] Notification.php
[ ] Transaction.php
[ ] OccupancyRequest.php
[ ] OccupancyContract.php
[ ] Commission.php
[ ] Activity.php
```

## 🌐 PHASE 4: ROUTES API (routes/api.php)
```
[X] Auth: login/register/refresh/logout/me/profile
[X] Properties: GET/POST/PUT/DELETE /{id}
[X] Admin: /admin/properties/validated, /admin/users/agents
[X] Agent: /agent/owners, /agent/owners/matricule/{matricule}
[X] Stripe: create-payment-intent, confirm-payment
```

## 🎯 PHASE 5: CONTROLLEURS (8 fichiers)
```
[X] AuthController.php (matricule agent login, auto-validation owners)
[X] PropertyController.php (auto-validation + star_rating)
[X] AdminController.php (rejectProperty, validatedProperties)
[ ] AgentController.php (createOwner by matricule)
[ ] StripeController.php (payment intent)
[ ] NotificationController.php
[ ] OccupancyController.php
[ ] TransactionController.php
```

## 🔐 PHASE 6: MIDDLEWARE
```
[ ] RoleMiddleware.php (role:admin|agent|owner)
[ ] Enregistrer Kernel.php
```

## ⚙️ PHASE 7: CONFIG
```
[X] .env (STRIPE_KEY, JWT_SECRET, MAIL)
[X] config/cors.php (supports_credentials=true)
[ ] config/jwt.php
[ ] Upload storage (photos/properties)
```

## 📧 PHASE 8: MAIL TEMPLATES
```
[ ] Mails: OwnerMatriculeMail, AgentRegistrationMail
[ ] Notification: NewProperty, PropertyRejected
```

## 🧪 PHASE 9: SEEDERS/FACTORIES
```
[ ] AdminSeeder (1 super admin)
[ ] PropertySeeder (20 propriétés test)
[ ] UserSeeder (agents/owners/clients)
```

## ✅ PHASE 10: TESTS CONFORMITÉ FRONTEND
| Test | Endpoint | Payload | Status |
|------|----------|---------|--------|
| [X] | POST /auth/login | {email, password, matricule} | 200 + token |
| [X] | POST /auth/register | {user_type: 'owner'} | 201 + PROP-XXXX |
| [X] | POST /properties | {title, city, price...} | 201 + auto-validated |
| [ ] | GET /properties | Client non-auth | 200 + validated only |
| [ ] | GET /admin/properties/validated | Admin | 200 + paginé |
| [ ] | POST /agent/owners | {matricule} | 200 + owner found |

## 🚀 COMMANDE FINALE
```bash
php artisan serve
# Frontend: baseUrl = http://10.0.2.2:8000/api/v1
```

**PROGRÈS: [45/100] - Copiez les fichiers de la spec précédente !**

