<?php

namespace Database\Factories;

use App\Models\Product;
use App\Models\Sale;
use Illuminate\Database\Eloquent\Factories\Factory;

class SaleLineFactory extends Factory
{
    public function definition(): array
    {
        return ['sale_id' => Sale::factory(), 'product_id' => Product::factory(), 'quantity' => 1, 'unit_price_cents' => 15000];
    }
}
