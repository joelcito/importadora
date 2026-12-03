<?php

namespace Database\Seeders;

use App\Models\Role;
use Illuminate\Database\Seeder;

class RoleSeeder extends Seeder
{
    public function run(): void
    {
        Role::firstOrCreate(['name' => Role::ADMINISTRATOR]);
        Role::firstOrCreate(['name' => 'Vendedor'], [
            'permissions' => ['manage-customers', 'view-inventory', 'sell', 'invoice'],
        ]);
        Role::firstOrCreate(['name' => 'Encargado de inventario'], [
            'permissions' => ['view-inventory', 'receive-stock'],
        ]);
    }
}
