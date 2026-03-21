# MIGRATIONS LARAVEL - SANS TERRITOIRES ✅

**Territoires supprimés partout ! Voici toutes les migrations corrigées.**

## 3️⃣ AGENT_PROFILES (SANS territoires)
```php
<?php
// 2024_01_01_000003_create_agent_profiles_table.php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void {
        Schema::create('agent_profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->unique()->onDelete('cascade');
            $table->string('registration_number')->unique(); // AGT-2024-000001
            $table->decimal('commission_rate', 5, 2)->default(10.00);
            $table->enum('validation_status', ['pending', 'validated', 'rejected'])->default('pending');
            $table->text('validation_notes')->nullable();
            // territories SUPPRIMÉ
            $table->timestamps();
        });
    }
    public function down(): void { Schema::dropIfExists('agent_profiles'); }
};
```

## 🗄️ AUTRES MIGRATIONS MODIFIÉES (3 fichiers touchés)
1. **MIGRATIONS_LARAVEL_COMPLETE.md** → Ligne `agent_profiles` corrigée
2. **ALL_16_MIGRATIONS_FULL_CODE.md** → Section 3 corrigée  
3. **TODO_BACKEND.md** → Phase 3 AgentProfile nettoyée

## ✅ VÉRIFICATION RAPIDE
```
# Dans agent_profiles migration, vérifier ABSENCE de:
# ❌ $table->json('territories')->default('[]');

# Doit contenir seulement:
registration_number, commission_rate, validation_status, validation_notes
```

## 🚀 COMMANDE
```bash
# Supprimer anciennes migrations si créées
php artisan migrate:rollback --step=10
# Copier nouvelles versions sans territoires
php artisan migrate
```

**✅ TERRITOIRES RETIRÉS DE TOUT !** Migration agent_profiles maintenant **clean** (4 champs essentiels).

**Prochaine étape ? Models ou Contrôleurs ?**

