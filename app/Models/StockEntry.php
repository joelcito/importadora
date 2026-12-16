<?php

namespace App\Models;

use App\Models\Concerns\BelongsToInventory;
use App\Models\Concerns\RecordsAuditActors;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['product_id', 'user_id', 'quantity', 'note', 'branch_id'])]
class StockEntry extends Model
{
    use BelongsToInventory, HasFactory, RecordsAuditActors;
}
