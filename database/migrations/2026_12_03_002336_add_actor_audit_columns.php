<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    private const TABLES = [
        'users', 'roles', 'products', 'stock_entries', 'sales', 'sale_lines',
        'cache', 'cache_locks', 'failed_jobs', 'job_batches', 'jobs', 'migrations',
        'password_reset_tokens', 'sessions',
    ];

    private const COLUMNS = [
        'usuario_registro_id', 'usuario_modificador_id', 'usuario_eliminador_id',
    ];

    public function up(): void
    {
        foreach (self::TABLES as $tableName) {
            Schema::table($tableName, function (Blueprint $table): void {
                foreach (self::COLUMNS as $column) {
                    $table->foreignId($column)->nullable()->constrained('users')->nullOnDelete();
                }
            });
        }

        foreach (['stock_entries', 'sales'] as $tableName) {
            DB::table($tableName)->update(['usuario_registro_id' => DB::raw('user_id')]);
        }

        DB::table('sale_lines')->update([
            'usuario_registro_id' => DB::table('sales')->select('user_id')
                ->whereColumn('sales.id', 'sale_lines.sale_id'),
        ]);
    }

    public function down(): void
    {
        foreach (array_reverse(self::TABLES) as $tableName) {
            Schema::table($tableName, function (Blueprint $table): void {
                foreach (self::COLUMNS as $column) {
                    $table->dropConstrainedForeignId($column);
                }
            });
        }
    }
};
