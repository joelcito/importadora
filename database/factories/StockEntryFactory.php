<?php

namespace Database\Factories;

use App\Models\Product;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class StockEntryFactory extends Factory
{
    public function definition(): array
    {
        return ['product_id' => Product::factory(), 'user_id' => User::factory(), 'quantity' => 10];
    }
}
