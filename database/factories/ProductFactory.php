<?php

namespace Database\Factories;

use Illuminate\Database\Eloquent\Factories\Factory;

class ProductFactory extends Factory
{
    public function definition(): array
    {
        return ['sku' => fake()->unique()->bothify('EL-####'), 'name' => fake()->words(3, true),
            'price_cents' => 15000, 'minimum_stock' => 3];
    }
}
