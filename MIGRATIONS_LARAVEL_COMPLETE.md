# MIGRATIONS LARAVEL COMPLÈTES POUR ORIZON ✅

**Copiez TOUS ces fichiers dans `database/migrations/` de votre projet Laravel.**

## 1️⃣ 2024_01_01_000001_create_users_table.php
```php
<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void {
        Schema::create('users', function (Blueprint $table) {
            $table->id();
            $table->string('first_name');
            $table->string('last_name');
            $table->string('email')->unique();
            $table->timestamp('email_verified_at')->nullable();
            $table->string('phone')->unique();
            $table->string('password');
            $table->enum('user_type', ['admin', 'agent', 'owner', 'user'])->default('user');
            $table->enum('status', ['pending', 'validated', 'rejected', 'inactive'])->default('pending');
            $table->string('matricule')->nullable()->unique(); // PROP-YYYY-XXXXXX, AGT-YYYY-XXXXXX
            $table->string('avatar')->nullable();
            $table->text('address')->nullable();
            $table->string('city')->nullable();
            $table->string('region')->nullable();
            $table->text('validation_notes')->nullable();
            $table->timestamp('validated_at')->nullable();
            $table->rememberToken();
            $table->timestamps();
        });
    }

    public function down(): void {
        Schema::dropIfExists('users');
    }
};
```

## 2️⃣ 2024_01_01_000002_create_properties_table.php
```php
<?php
// Migration EXACTE du model Property frontend
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void {
        Schema::create('properties', function (Blueprint $table) {
            $table->id();
            $table->string('title');
            $table->text('description');
            $table->enum('catalog_type', ['residential', 'commercial', 'project'])->default('residential');
            $table->enum('property_type', ['apartment','house','villa','studio','bureau','land','commercial','garage']);
            $table->enum('operation_type', ['rent','sale','lease','reservation']);
            $table->decimal('price', 12, 2);
            $table->string('currency', 3)->default('XOF');
            $table->string('price_period')->nullable(); // monthly, yearly, daily
            $table->enum('condition', ['new','good','average','renovation_needed'])->default('good');
            $table->string('address');
            $table->string('city');
            $table->string('region')->nullable();
            $table->string('neighborhood')->nullable();
            $table->decimal('latitude', 10, 8);
            $table->decimal('longitude', 11, 8);
            $table->unsignedInteger('bedrooms')->default(0);
            $table->unsignedInteger('bathrooms')->default(0);
            $table->decimal('surface_area', 8, 2)->default(0);
            $table->unsignedInteger('floors')->default(1);
            $table->integer('star_rating')->default(1);
            $table->json('photos'); // [{"photo_url": "...", "is_main": true}]
            $table->json('amenities')->default('[]');
            
            // Owner/Agent
            $table->foreignId('owner_id')->constrained('users')->onDelete('cascade');
            $table->string('owner_name');
            $table->string('owner_phone')->nullable();
            $table->string('owner_matricule')->nullable();
            $table->foreignId('agent_id')->nullable()->constrained('users');
            $table->string('agent_name')->nullable();
            
            // Status/Availability
            $table->boolean('is_available')->default(true);
            $table->boolean('is_featured')->default(false);
            $table->boolean('is_occupied')->default(false);
            $table->foreignId('occupied_by_user_id')->nullable()->constrained('users');
            $table->string('occupied_by_user_name')->nullable();
            $table->timestamp('occupied_at')->nullable();
            $table->string('contract_url')->nullable();
            
            // Validation workflow
            $table->enum('status', ['pending', 'validated', 'rejected'])->default('pending');
            $table->boolean('was_auto_validated')->default(false);
            $table->text('rejection_reason')->nullable();
            $table->foreignId('rejected_by_admin_id')->nullable()->constrained('users');
            
            $table->timestamps();
            
            $table->index(['status', 'is_available']);
            $table->index('city');
            $table->index('created_at');
        });
    }
};
```

## 3️⃣ 2024_01_01_000003_create_agent_profiles_table.php
```php
<?php
Schema::create('agent_profiles', function (Blueprint $table) {
    $table->id();
    $table->foreignId('user_id')->constrained()->unique()->onDelete('cascade');
    $table->string('registration_number')->unique(); // AGT-YYYY-XXXXXX
    $table->decimal('commission_rate', 5, 2)->default(10.00);
    $table->enum('validation_status', ['pending', 'validated', 'rejected'])->default('pending');
    $table->text('validation_notes')->nullable();
    $table->json('territories')->default('[]'); // ["Lomé", "Kara"]
    $table->timestamps();
});
```

## 4️⃣ 2024_01_01_000004_create_owner_profiles_table.php
```php
<?php
Schema::create('owner_profiles', function (Blueprint $table) {
    $table->id();
    $table->foreignId('user_id')->constrained()->unique()->onDelete('cascade');
    $table->enum('owner_type', ['individual', 'company'])->default('individual');
    $table->string('company_name')->nullable();
    $table->enum('validation_status', ['pending', 'validated', 'rejected'])->default('pending');
    $table->text('validation_notes')->nullable();
    $table->timestamps();
});
```

## 5️⃣ 2024_01_01_000005_create_notifications_table.php
```php
<?php
Schema::create('notifications', function (Blueprint $table) {
    $table->id();
    $table->foreignId('user_id')->constrained()->onDelete('cascade');
    $table->string('type'); // new_property, property_rejected
    $table->string('title');
    $table->text('message');
    $table->json('data')->nullable();
    $table->string('action_route')->nullable();
    $table->boolean('is_read')->default(false);
    $table->timestamps();
    
    $table->index(['user_id', 'is_read']);
});
```

## 6️⃣ 2024_01_01_000006_create_transactions_table.php
```php
<?php
Schema::create('transactions', function (Blueprint $table) {
    $table->id();
    $table->foreignId('user_id')->constrained();
    $table->foreignId('property_id')->nullable()->constrained();
    $table->decimal('amount', 12, 2);
    $table->string('currency', 3)->default('XOF');
    $table->string('stripe_payment_intent_id')->nullable()->unique();
    $table->string('status')->default('pending'); // pending, succeeded, failed
    $table->string('type'); // rent_payment, commission, subscription
    $table->timestamps();
});
```

## 7️⃣ 2024_01_01_000007_create_occupancy_requests_table.php
```php
<?php
Schema::create('occupancy_requests', function (Blueprint $table) {
    $table->id();
    $table->foreignId('property_id')->constrained();
    $table->foreignId('client_id')->constrained('users');
    $table->foreignId('agent_id')->nullable()->constrained('users');
    $table->date('start_date');
    $table->date('end_date');
    $table->decimal('proposed_amount', 12, 2);
    $table->enum('status', ['pending', 'approved', 'rejected'])->default('pending');
    $table->text('rejection_reason')->nullable();
    $table->timestamps();
});
```

## 8️⃣ 2024_01_01_000008_create_occupancy_contracts_table.php
```php
<?php
Schema::create('occupancy_contracts', function (Blueprint $table) {
    $table->id();
    $table->foreignId('property_id')->constrained();
    $table->foreignId('tenant_id')->constrained('users');
    $table->foreignId('owner_id')->constrained('users');
    $table->foreignId('agent_id')->nullable()->constrained('users');
    $table->decimal('monthly_rent', 12, 2);
    $table->date('start_date');
    $table->date('end_date');
    $table->string('contract_url'); // S3/PDF
    $table->boolean('is_active')->default(true);
    $table->timestamps();
});
```

## 9️⃣ 2024_01_01_000009_create_commissions_table.php
```php
<?php
Schema::create('commissions', function (Blueprint $table) {
    $table->id();
    $table->foreignId('agent_id')->constrained('users');
    $table->foreignId('property_id')->constrained();
    $table->foreignId('transaction_id')->nullable()->constrained();
    $table->decimal('amount', 12, 2);
    $table->decimal('rate', 5, 2); // 10.00%
    $table->enum('status', ['pending', 'paid', 'cancelled'])->default('pending');
    $table->timestamps();
});
```

## 🔟 2024_01_01_000010_create_admin_activities_table.php (Admin logs)
```php
<?php
Schema::create('admin_activities', function (Blueprint $table) {
    $table->id();
    $table->foreignId('admin_id')->constrained('users');
    $table->string('action'); // property_rejected, user_validated
    $table->foreignId('target_id')->nullable(); // property_id, user_id
    $table->string('target_type');
    $table->json('details')->nullable();
    $table->timestamps();
    
    $table->index(['admin_id', 'created_at']);
});
```

## 🚀 COMMANDE EXÉCUTION
```bash
cd votre-projet-laravel
# Copier les 10 fichiers ci-dessus dans database/migrations/
php artisan migrate:fresh
php artisan tinker
>>> App\Models\User::count() // Devrait retourner >0 après seeders
```

**✅ TOUTES les migrations frontend-conformes sont là ! Prochaine étape: Modèles.**

