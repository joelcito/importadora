<?php

namespace App\Models;

use App\Models\Concerns\RecordsAuditActors;
use App\Models\Concerns\SoftDeletesWithAuditActors;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['name', 'document', 'email', 'phone'])]
class Customer extends Model
{
    use RecordsAuditActors, SoftDeletesWithAuditActors;
}
