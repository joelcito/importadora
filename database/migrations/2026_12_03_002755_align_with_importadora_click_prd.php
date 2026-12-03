<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('branches', function (Blueprint $table): void {
            $table->id();
            $table->string('code', 30)->unique();
            $table->string('name', 160);
            $table->string('address', 255)->nullable();
            $this->audit($table, true);
        });
        Schema::create('customers', function (Blueprint $table): void {
            $table->id();
            $table->string('name', 160);
            $table->string('document', 40)->nullable()->unique();
            $table->string('email', 255)->nullable();
            $table->string('phone', 40)->nullable();
            $this->audit($table, true);
        });
        Schema::create('categories', function (Blueprint $table): void {
            $table->id();
            $table->string('name', 160)->unique();
            $table->string('description', 255)->nullable();
            $this->audit($table, true);
        });
        Schema::table('roles', function (Blueprint $table): void {
            $table->json('permissions')->nullable();
        });
        Schema::table('products', function (Blueprint $table): void {
            $table->foreignId('category_id')->nullable()->constrained()->restrictOnDelete();
            $table->boolean('requires_serial')->default(false);
        });
        Schema::table('stock_entries', function (Blueprint $table): void {
            $table->foreignId('branch_id')->nullable()->constrained()->restrictOnDelete();
            $table->index(['branch_id', 'product_id', 'id']);
        });
        Schema::table('sales', function (Blueprint $table): void {
            $table->foreignId('branch_id')->nullable()->constrained()->restrictOnDelete();
            $table->foreignId('customer_id')->nullable()->constrained()->restrictOnDelete();
            $table->index(['branch_id', 'id']);
        });
        Schema::create('branch_stocks', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('branch_id')->constrained()->restrictOnDelete();
            $table->foreignId('product_id')->constrained()->restrictOnDelete();
            $table->bigInteger('quantity')->default(0);
            $table->unique(['branch_id', 'product_id']);
            $this->audit($table);
        });
        Schema::create('serial_units', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('branch_id')->constrained()->restrictOnDelete();
            $table->foreignId('product_id')->constrained()->restrictOnDelete();
            $table->foreignId('stock_entry_id')->constrained()->restrictOnDelete();
            $table->foreignId('sale_line_id')->nullable()->constrained()->restrictOnDelete();
            $table->string('serial', 120)->unique();
            $table->index(['branch_id', 'product_id', 'sale_line_id']);
            $this->audit($table);
        });
        Schema::create('receipts', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('sale_id')->unique()->constrained()->restrictOnDelete();
            $table->json('details');
            $this->audit($table);
        });
        Schema::create('invoices', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('sale_id')->unique()->constrained()->restrictOnDelete();
            $table->string('status', 20)->default('pending');
            $table->string('cuf', 128)->nullable()->unique();
            $table->string('reception_code', 128)->nullable();
            $table->string('message', 500)->nullable();
            $this->audit($table);
        });
        if (DB::getDriverName() === 'pgsql') {
            DB::statement('ALTER TABLE branch_stocks ADD CONSTRAINT branch_stocks_nonnegative CHECK (quantity >= 0)');
            DB::statement("ALTER TABLE invoices ADD CONSTRAINT invoices_valid_state CHECK (status IN ('pending', 'processing', 'accepted', 'rejected') AND (status <> 'accepted' OR (cuf IS NOT NULL AND reception_code IS NOT NULL)))");
        }

        $branch = DB::table('branches')->insertGetId([
            'code' => 'PRINCIPAL', 'name' => 'Sucursal Principal', 'created_at' => now(), 'updated_at' => now(),
        ]);
        DB::table('stock_entries')->update(['branch_id' => $branch]);
        DB::table('sales')->update(['branch_id' => $branch]);
        DB::table('branch_stocks')->insertUsing(
            ['branch_id', 'product_id', 'quantity', 'created_at', 'updated_at'],
            DB::table('products')->selectRaw('?, id, stock, ?, ?', [$branch, now(), now()])->where('stock', '>', 0),
        );
    }

    public function down(): void
    {
        foreach (['invoices', 'receipts', 'serial_units', 'branch_stocks'] as $tableName) {
            Schema::dropIfExists($tableName);
        }
        Schema::table('sales', function (Blueprint $table): void {
            $table->dropIndex(['branch_id', 'id']);
            $table->dropConstrainedForeignId('branch_id');
            $table->dropConstrainedForeignId('customer_id');
        });
        Schema::table('stock_entries', function (Blueprint $table): void {
            $table->dropIndex(['branch_id', 'product_id', 'id']);
            $table->dropConstrainedForeignId('branch_id');
        });
        Schema::table('products', function (Blueprint $table): void {
            $table->dropConstrainedForeignId('category_id');
            $table->dropColumn('requires_serial');
        });
        Schema::table('roles', fn (Blueprint $table) => $table->dropColumn('permissions'));
        foreach (['categories', 'customers', 'branches'] as $tableName) {
            Schema::dropIfExists($tableName);
        }
    }

    private function audit(Blueprint $table, bool $softDeletes = false): void
    {
        foreach (['usuario_registro_id', 'usuario_modificador_id', 'usuario_eliminador_id'] as $column) {
            $table->foreignId($column)->nullable()->constrained('users')->nullOnDelete();
        }
        $table->timestamps();
        if ($softDeletes) {
            $table->softDeletes();
        }
    }
};
