<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreStockEntryRequest;
use App\Models\Product;
use App\Models\StockEntry;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class StockEntryController extends Controller
{
    public function index(): AnonymousResourceCollection
    {
        return JsonResource::collection(StockEntry::with('product:id,sku,name')->latest('id')->paginate(20));
    }

    public function store(StoreStockEntryRequest $request): JsonResource
    {
        $data = $request->validated();

        $entry = DB::transaction(function () use ($data, $request): StockEntry {
            $product = Product::whereKey($data['product_id'])->lockForUpdate()->first();
            if (! $product) {
                throw ValidationException::withMessages(['product_id' => 'Selecciona un producto activo.']);
            }

            $entry = $product->stockEntries()->create($data + ['user_id' => $request->user()->id]);
            $product->increment('stock', (int) $data['quantity']);

            return $entry->load('product:id,sku,name');
        }, 3);

        return new JsonResource($entry);
    }
}
