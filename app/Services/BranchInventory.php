<?php

namespace App\Services;

use App\Models\Branch;
use App\Models\BranchStock;
use App\Models\Product;
use Illuminate\Validation\ValidationException;

class BranchInventory
{
    public function branch(?int $id, bool $lock = false): Branch
    {
        $query = Branch::query();
        $id === null ? $query->where('code', Branch::DEFAULT_CODE) : $query->whereKey($id);

        $branch = $query->when($lock, fn ($query) => $query->lockForUpdate())->first();
        if (! $branch) {
            throw ValidationException::withMessages(['branch_id' => 'Selecciona una sucursal activa.']);
        }

        return $branch;
    }

    public function stock(Branch $branch, Product $product): BranchStock
    {
        return BranchStock::firstOrNew(['branch_id' => $branch->id, 'product_id' => $product->id], ['quantity' => 0]);
    }

    public function change(BranchStock $stock, Product $product, int $quantity): void
    {
        $stock->quantity += $quantity;
        $stock->save();
        $product->forceFill(['stock' => $product->stock + $quantity])->save();
    }
}
