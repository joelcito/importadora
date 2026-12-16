<?php

namespace App\Models;

use App\Models\Concerns\BelongsToInventory;
use App\Models\Concerns\RecordsAuditActors;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['branch_id', 'product_id', 'stock_entry_id', 'sale_line_id', 'serial'])]
class SerialUnit extends Model
{
    use BelongsToInventory, RecordsAuditActors;
}
