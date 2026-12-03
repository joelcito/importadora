<?php

namespace App\Models;

use App\Models\Concerns\RecordsAuditActors;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['branch_id', 'product_id', 'quantity'])]
class BranchStock extends Model
{
    use RecordsAuditActors;
}
