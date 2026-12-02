<?php

namespace Database\Seeders;

use App\Models\Role;
use App\Models\User;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $this->call(RoleSeeder::class);

        $email = config('auth.bootstrap_admin.email');
        $password = config('auth.bootstrap_admin.password');

        if (filled($email) && filled($password)) {
            User::firstOrCreate(['email' => strtolower($email)], [
                'name' => 'Administrador',
                'password' => $password,
                'role_id' => Role::where('name', Role::ADMINISTRATOR)->value('id'),
            ]);
        }
    }
}
