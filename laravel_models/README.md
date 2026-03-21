# Laravel Real Estate Models

Copy these to your Laravel project's `app/Models/` directory.

For each model:
1. Run artisan command (if not using existing migrations).
2. Relations are bidirectional.
3. Use in API controllers for CRUD.

Test: `php artisan tinker` -> `User::with('properties')->first()`

