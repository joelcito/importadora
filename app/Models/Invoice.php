<?php

namespace App\Models;

use App\Models\Concerns\RecordsAuditActors;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['sale_id', 'status', 'cuf', 'reception_code', 'message'])]
class Invoice extends Model
{
    use RecordsAuditActors;
}
