<?php

namespace App\Http\Controllers;

use App\Models\Product;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Resources\Json\JsonResource;

class InventoryController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        $state = $request->validate(['state' => ['nullable', 'in:low,out']])['state'] ?? null;

        return JsonResource::collection(Product::query()
            ->when($state === 'low', fn ($query) => $query->whereColumn('stock', '<=', 'minimum_stock'))
            ->when($state === 'out', fn ($query) => $query->where('stock', 0))
            ->orderBy('name')->orderBy('id')->paginate(20));
    }

    public function show(Product $product): JsonResponse
    {
        return response()->json([
            'product' => $product,
            'entries' => $product->stockEntries()->latest('id')->paginate(10, pageName: 'entries_page'),
            'sales' => $product->saleLines()->latest('id')->paginate(10, pageName: 'sales_page'),
        ]);
    }
}
