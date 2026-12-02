<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable(['user_id', 'customer', 'total_cents'])]
class Sale extends Model
{
    use HasFactory;

    public function lines(): HasMany
    {
        return $this->hasMany(SaleLine::class);
    }
}
