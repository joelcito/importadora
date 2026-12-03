<?php

namespace App\Models;

use App\Models\Concerns\RecordsAuditActors;
use App\Models\Concerns\SoftDeletesWithAuditActors;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable(['sku', 'name', 'description', 'price_cents', 'minimum_stock', 'category_id', 'requires_serial'])]
class Product extends Model
{
    use HasFactory, RecordsAuditActors, SoftDeletesWithAuditActors;

    protected function casts(): array
    {
        return ['requires_serial' => 'boolean'];
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class)->withTrashed();
    }

    public function stockEntries(): HasMany
    {
        return $this->hasMany(StockEntry::class);
    }

    public function saleLines(): HasMany
    {
        return $this->hasMany(SaleLine::class);
    }
}
