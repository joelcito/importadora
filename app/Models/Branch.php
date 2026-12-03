<?php

namespace App\Models;

use App\Models\Concerns\RecordsAuditActors;
use App\Models\Concerns\SoftDeletesWithAuditActors;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['code', 'name', 'address'])]
class Branch extends Model
{
    use RecordsAuditActors, SoftDeletesWithAuditActors;

    public const DEFAULT_CODE = 'PRINCIPAL';
}
