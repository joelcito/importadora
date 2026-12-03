<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreStockEntryRequest;
use App\Models\Product;
use App\Models\SerialUnit;
use App\Models\StockEntry;
use App\Services\BranchInventory;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class StockEntryController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        $branch = $request->validate(['branch_id' => ['nullable', 'integer']])['branch_id'] ?? null;

        return JsonResource::collection(StockEntry::with(['product:id,sku,name', 'branch:id,name'])
            ->when($branch, fn ($query, $id) => $query->where('branch_id', $id))
            ->latest('id')->paginate(20));
    }

    public function store(StoreStockEntryRequest $request, BranchInventory $inventory): JsonResource
    {
        $data = $request->validated();

        $entry = DB::transaction(function () use ($data, $request, $inventory): StockEntry {
            $branch = $inventory->branch($data['branch_id'] ?? null, lock: true);
            $product = Product::whereKey($data['product_id'])->lockForUpdate()->first();
            if (! $product) {
                throw ValidationException::withMessages(['product_id' => 'Selecciona un producto activo.']);
            }
            $serials = array_map(strtoupper(...), $data['serials'] ?? []);
            if ($product->requires_serial ? count($serials) !== (int) $data['quantity'] : $serials !== []) {
                throw ValidationException::withMessages(['serials' => $product->requires_serial
                    ? 'Ingresa una serie diferente por cada unidad recibida.'
                    : 'Este producto se controla por cantidad.']);
            }
            if ($serials && SerialUnit::whereIn('serial', $serials)->exists()) {
                throw ValidationException::withMessages(['serials' => 'Ya existe uno de los números de serie.']);
            }
            $entry = $product->stockEntries()->create([
                'branch_id' => $branch->id, 'user_id' => $request->user()->id,
                'quantity' => $data['quantity'], 'note' => $data['note'] ?? null,
            ]);
            foreach ($serials as $serial) {
                $unit = SerialUnit::createOrFirst(['serial' => $serial], [
                    'branch_id' => $branch->id, 'product_id' => $product->id,
                    'stock_entry_id' => $entry->id,
                ]);
            }
            $inventory->change($inventory->stock($branch, $product), $product, (int) $data['quantity']);

            return $entry->load(['product:id,sku,name', 'branch:id,name']);
        }, 3);

        return new JsonResource($entry);
    }
}
