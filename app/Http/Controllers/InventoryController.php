<?php

namespace App\Http\Controllers;

use App\Models\BranchStock;
use App\Models\Product;
use App\Services\BranchInventory;
use Illuminate\Database\Query\JoinClause;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Resources\Json\JsonResource;

class InventoryController extends Controller
{
    public function index(Request $request, BranchInventory $inventory): AnonymousResourceCollection
    {
        $data = $request->validate(['state' => ['nullable', 'in:low,out'], 'branch_id' => ['nullable', 'integer']]);
        $branch = $inventory->branch($data['branch_id'] ?? null);
        $state = $data['state'] ?? null;

        $products = Product::query()->select('products.*')->selectRaw('COALESCE(balance.quantity, 0) as local_stock')
            ->leftJoin('branch_stocks as balance', function (JoinClause $join) use ($branch): void {
                $join->on('balance.product_id', '=', 'products.id')->where('balance.branch_id', $branch->id);
            })
            ->when($state === 'low', fn ($query) => $query->whereRaw('COALESCE(balance.quantity, 0) <= products.minimum_stock'))
            ->when($state === 'out', fn ($query) => $query->whereRaw('COALESCE(balance.quantity, 0) = 0'))
            ->orderBy('products.name')->orderBy('products.id')->paginate(20)
            ->through(function (Product $product): Product {
                $product->setAttribute('stock', (int) $product->getAttribute('local_stock'));
                $product->offsetUnset('local_stock');

                return $product;
            });

        return JsonResource::collection($products);
    }

    public function show(Request $request, Product $product, BranchInventory $inventory): JsonResponse
    {
        $branch = $inventory->branch($request->validate(['branch_id' => ['nullable', 'integer']])['branch_id'] ?? null);
        $product->setAttribute('stock', (int) BranchStock::where('branch_id', $branch->id)->where('product_id', $product->id)->value('quantity'));

        return response()->json([
            'branch' => $branch,
            'product' => $product,
            'entries' => $product->stockEntries()->where('branch_id', $branch->id)->latest('id')->paginate(10, pageName: 'entries_page'),
            'sales' => $product->saleLines()->whereHas('sale', fn ($query) => $query->where('branch_id', $branch->id))
                ->latest('id')->paginate(10, pageName: 'sales_page'),
        ]);
    }
}
