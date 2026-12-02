<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('products', function (Blueprint $table): void {
            $table->id();
            $table->string('sku', 40)->unique();
            $table->string('name', 160);
            $table->string('description', 500)->nullable();
            $table->integer('price_cents');
            $table->integer('minimum_stock')->default(0);
            $table->bigInteger('stock')->default(0);
            $table->timestamps();
            $table->softDeletes();
        });
        Schema::create('stock_entries', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('product_id')->constrained()->restrictOnDelete();
            $table->foreignId('user_id')->constrained()->restrictOnDelete();
            $table->integer('quantity');
            $table->string('note', 255)->nullable();
            $table->timestamps();
            $table->index(['product_id', 'id']);
        });
        Schema::create('sales', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('user_id')->constrained()->restrictOnDelete();
            $table->string('customer', 160)->nullable();
            $table->bigInteger('total_cents');
            $table->timestamps();
        });
        Schema::create('sale_lines', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('sale_id')->constrained()->restrictOnDelete();
            $table->foreignId('product_id')->constrained()->restrictOnDelete();
            $table->integer('quantity');
            $table->integer('unit_price_cents');
            $table->timestamps();
            $table->unique(['sale_id', 'product_id']);
            $table->index(['product_id', 'id']);
        });

        if (DB::getDriverName() === 'pgsql') {
            DB::statement('ALTER TABLE products ADD CONSTRAINT products_valid_values CHECK (price_cents BETWEEN 1 AND 10000000 AND minimum_stock BETWEEN 0 AND 100000 AND stock >= 0)');
            DB::statement('ALTER TABLE stock_entries ADD CONSTRAINT stock_entries_valid_quantity CHECK (quantity BETWEEN 1 AND 100000)');
            DB::statement('ALTER TABLE sales ADD CONSTRAINT sales_valid_total CHECK (total_cents > 0)');
            DB::statement('ALTER TABLE sale_lines ADD CONSTRAINT sale_lines_valid_values CHECK (quantity BETWEEN 1 AND 100000 AND unit_price_cents BETWEEN 1 AND 10000000)');
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('sale_lines');
        Schema::dropIfExists('sales');
        Schema::dropIfExists('stock_entries');
        Schema::dropIfExists('products');
    }
};
