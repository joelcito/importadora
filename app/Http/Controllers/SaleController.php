<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreSaleRequest;
use App\Models\Product;
use App\Models\Sale;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class SaleController extends Controller
{
    public function index(): AnonymousResourceCollection
    {
        return JsonResource::collection(Sale::withCount('lines')->latest('id')->paginate(20));
    }

    public function show(Sale $sale): JsonResource
    {
        return new JsonResource($sale->load('lines.product:id,sku,name'));
    }

    public function store(StoreSaleRequest $request): JsonResource
    {
        $data = $request->validated();

        $sale = DB::transaction(function () use ($data, $request): Sale {
            $products = Product::whereKey(array_column($data['lines'], 'product_id'))
                ->orderBy('id')->lockForUpdate()->get()->keyBy('id');
            $total = 0;
            $lines = [];

            foreach ($data['lines'] as $index => $line) {
                $product = $products->get($line['product_id']);
                if (! $product || $product->stock < $line['quantity']) {
                    throw ValidationException::withMessages([
                        "lines.$index.quantity" => $product
                            ? "Stock insuficiente para {$product->name}: disponibles {$product->stock}."
                            : 'Selecciona un producto activo.',
                    ]);
                }

                $total += $product->price_cents * $line['quantity'];
                $lines[] = $line + ['unit_price_cents' => $product->price_cents];
            }

            $sale = Sale::create([
                'user_id' => $request->user()->id,
                'customer' => $data['customer'] ?? null,
                'total_cents' => $total,
            ]);
            $sale->lines()->createMany($lines);

            foreach ($lines as $line) {
                $products->get($line['product_id'])->decrement('stock', (int) $line['quantity']);
            }

            return $sale->load('lines.product:id,sku,name');
        }, 3);

        return new JsonResource($sale);
    }
}
