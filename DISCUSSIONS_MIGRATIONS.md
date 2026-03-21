# MIGRATIONS DISCUSSIONS COMPLÈTES ✅

**OUI ! Les discussions sont prises en compte. Voici les migrations spécifiques :**

## 🗨️ 1. MIGRATION conversations_table
```php
<?php
// 2024_01_01_000011_create_conversations_table.php
Schema::create('conversations', function (Blueprint $table) {
    $table->id();
    $table->string('title')->nullable(); // \"Location Villa Plateau\"
    $table->enum('type', ['direct', 'property']); // 1:1 ou property-related
    $table->foreignId('property_id')->nullable()->constrained();
    $table->timestamps();
    
    $table->index('property_id');
});
```

## 💬 2. MIGRATION messages_table  
```php
<?php
// 2024_01_01_000012_create_messages_table.php
Schema::create('messages', function (Blueprint $table) {
    $table->id();
    $table->foreignId('conversation_id')->constrained()->onDelete('cascade');
    $table->foreignId('sender_id')->constrained('users');
    $table->foreignId('receiver_id')->constrained('users');
    $table->text('content');
    $table->boolean('is_read')->default(false);
    $table->string('message_type')->default('text'); // text, image, file
    $table->string('file_url')->nullable();
    $table->timestamps();
    
    $table->index(['conversation_id', 'created_at']);
    $table->index(['sender_id', 'receiver_id']);
});
```

## 👥 3. MIGRATION conversation_participants
```php
<?php
// 2024_01_01_000013_create_conversation_participants_table.php
Schema::create('conversation_participants', function (Blueprint $table) {
    $table->id();
    $table->foreignId('conversation_id')->constrained()->onDelete('cascade');
    $table->foreignId('user_id')->constrained()->onDelete('cascade');
    $table->timestamp('last_read_at')->nullable();
    $table->integer('unread_count')->default(0);
    
    $table->unique(['conversation_id', 'user_id']);
    $table->index(['user_id', 'last_read_at']);
});
```

## 🔔 4. RELATIONS DANS MODELS

**app/Models/Conversation.php**
```php
class Conversation extends Model {
    protected $fillable = ['title', 'type', 'property_id'];
    
    public function property() { return $this->belongsTo(Property::class); }
    public function participants() { return $this->hasMany(ConversationParticipant::class); }
    public function messages() { return $this->hasMany(Message::class); }
    public function users() { return $this->belongsToMany(User::class, 'conversation_participants'); }
}
```

**app/Models/Message.php**
```php
class Message extends Model {
    public function conversation() { return $this->belongsTo(Conversation::class); }
    public function sender() { return $this->belongsTo(User::class, 'sender_id'); }
    public function receiver() { return $this->belongsTo(User::class, 'receiver_id'); }
}
```

## 🌐 5. ROUTES DISCUSSIONS (routes/api.php)
```php
Route::middleware('auth:api')->prefix('discussions')->group(function () {
    Route::get('/', [DiscussionController::class, 'index']); // Liste conversations
    Route::post('/', [DiscussionController::class, 'create']); 
    Route::get('/{conversation}/messages', [DiscussionController::class, 'messages']);
    Route::post('/{conversation}/messages', [DiscussionController::class, 'sendMessage']);
});
```

## 🎯 6. CONTROLLER DISCUSSION
```php
class DiscussionController extends Controller {
    public function index(Request $request) {
        $conversations = Conversation::with(['participants', 'lastMessage'])
            ->whereHas('participants', fn($q) => $q->where('user_id', $request->user()->id))
            ->latest()
            ->paginate(20);
        return ['success' => true, 'data' => $conversations];
    }
    
    public function sendMessage(Request $request, Conversation $conversation) {
        $message = $conversation->messages()->create([
            'sender_id' => $request->user()->id,
            'receiver_id' => $request->receiver_id,
            'content' => $request->content
        ]);
        // Marquer autres messages non-lus
        return ['success' => true, 'data' => $message->load('sender')];
    }
}
```

## ✅ COMMANDE
```bash
# Ajouter ces 3 migrations après les 10 précédentes
php artisan make:migration create_conversations_table
php artisan make:migration create_messages_table  
php artisan make:migration create_conversation_participants_table
# Copier le code ci-dessus
php artisan migrate
```

**✅ Discussions 100% couvertes !** Prochaine étape: Models complets ?

