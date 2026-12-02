<?php

namespace App\Http\Controllers;

use App\Http\Requests\SaveProductRequest;
use App\Models\Product;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;

class ProductController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        $search = $request->validate(['search' => ['nullable', 'string', 'max:160']])['search'] ?? '';

        return JsonResource::collection(Product::query()
            ->when($request->boolean('archived'), fn ($query) => $query->onlyTrashed())
            ->when($search !== '', fn ($query) => $query->where(function ($query) use ($search): void {
                $query->whereLike('sku', '%'.$search.'%')->orWhereLike('name', '%'.$search.'%');
            }))
            ->orderBy('name')->orderBy('id')->paginate(20));
    }

    public function store(SaveProductRequest $request): JsonResource
    {
        return new JsonResource(Product::create($request->validated())->refresh());
    }

    public function update(SaveProductRequest $request, Product $product): JsonResource
    {
        DB::transaction(function () use ($request, $product): void {
            Product::whereKey($product->id)->lockForUpdate()->firstOrFail()->update($request->validated());
        }, 3);

        return new JsonResource($product->refresh());
    }

    public function destroy(Product $product): Response
    {
        DB::transaction(function () use ($product): void {
            $locked = Product::whereKey($product->id)->lockForUpdate()->firstOrFail();
            abort_if($locked->stock > 0, 422, 'Solo se pueden archivar productos sin existencias.');
            $locked->delete();
        }, 3);

        return response()->noContent();
    }

    public function restore(Product $product): JsonResource
    {
        $product->restore();

        return new JsonResource($product);
    }
}
