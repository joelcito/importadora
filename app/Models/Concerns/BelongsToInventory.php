<?php

namespace App\Models\Concerns;

use App\Models\Branch;
use App\Models\Product;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

trait BelongsToInventory
{
    /** @return BelongsTo<Product, $this> */
    public function product(): BelongsTo
    {
        return $this->belongsTo(Product::class)->withTrashed();
    }

    /** @return BelongsTo<Branch, $this> */
    public function branch(): BelongsTo
    {
        return $this->belongsTo(Branch::class)->withTrashed();
    }
}
