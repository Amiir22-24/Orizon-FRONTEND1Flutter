<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\DB;
use App\Models\User;

class AdminSeeder extends Seeder
{
    public function run(): void
    {
        // Super Admin - ID=1 pour tests
        DB::table('users')->insert([
            'id' => 1,
            'first_name' => 'Super',
            'last_name' => 'Admin',
            'email' => 'admin@ori.com',
            'phone' => '+2250700000001',
            'password' => Hash::make('password123'),
            'user_type' => 'admin',
            'status' => 'validated',
            'is_active' => true,
            'avatar' => 'https://ui-avatars.com/api/?name=Admin&background=1e88e5&color=fff&size=128&bold=true',
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        echo "✅ Admin créé (ID=1): admin@ori.com / password123\\n";
    }
}

