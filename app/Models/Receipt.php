<?php

namespace App\Models;

use App\Models\Concerns\RecordsAuditActors;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['sale_id', 'details'])]
class Receipt extends Model
{
    use RecordsAuditActors;

    protected function casts(): array
    {
        return ['details' => 'array'];
    }
}
