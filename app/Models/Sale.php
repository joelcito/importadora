<?php

namespace App\Models;

use App\Models\Concerns\RecordsAuditActors;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

#[Fillable(['user_id', 'customer', 'total_cents', 'branch_id', 'customer_id'])]
class Sale extends Model
{
    use HasFactory, RecordsAuditActors;

    public function lines(): HasMany
    {
        return $this->hasMany(SaleLine::class);
    }

    public function branch(): BelongsTo
    {
        return $this->belongsTo(Branch::class)->withTrashed();
    }

    public function receipt(): HasOne
    {
        return $this->hasOne(Receipt::class);
    }

    public function invoice(): HasOne
    {
        return $this->hasOne(Invoice::class);
    }
}
