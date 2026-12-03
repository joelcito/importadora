<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreSaleRequest;
use App\Models\Customer;
use App\Models\Product;
use App\Models\Sale;
use App\Models\SerialUnit;
use App\Services\BranchInventory;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class SaleController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        $branch = $request->validate(['branch_id' => ['nullable', 'integer']])['branch_id'] ?? null;

        return JsonResource::collection(Sale::withCount('lines')->with('branch:id,name')
            ->when($branch, fn ($query, $id) => $query->where('branch_id', $id))
            ->latest('id')->paginate(20));
    }

    public function show(Sale $sale): JsonResource
    {
        return new JsonResource($sale->load(['branch:id,code,name', 'lines.product:id,sku,name', 'lines.serialUnits:id,sale_line_id,serial']));
    }

    public function store(StoreSaleRequest $request, BranchInventory $inventory): JsonResource
    {
        $data = $request->validated();

        $sale = DB::transaction(function () use ($data, $request, $inventory): Sale {
            $branch = $inventory->branch($data['branch_id'] ?? null, lock: true);
            $customer = isset($data['customer_id']) ? Customer::find($data['customer_id']) : null;
            if (isset($data['customer_id']) && ! $customer) {
                throw ValidationException::withMessages(['customer_id' => 'Selecciona un cliente activo.']);
            }
            $products = Product::whereKey(array_column($data['lines'], 'product_id'))
                ->orderBy('id')->lockForUpdate()->get()->keyBy('id');
            $total = 0;
            $lines = [];

            foreach ($data['lines'] as $index => $line) {
                $product = $products->get($line['product_id']);
                $stock = $product ? $inventory->stock($branch, $product) : null;
                if (! $stock || $stock->quantity < $line['quantity']) {
                    throw ValidationException::withMessages([
                        "lines.$index.quantity" => $product
                            ? "Stock insuficiente para {$product->name}: disponibles {$stock->quantity}."
                            : 'Selecciona un producto activo.',
                    ]);
                }

                $serials = $line['serial_unit_ids'] ?? [];
                if ($product->requires_serial ? count($serials) !== (int) $line['quantity'] : $serials !== []) {
                    throw ValidationException::withMessages(["lines.$index.serial_unit_ids" => $product->requires_serial
                        ? 'Selecciona una serie por cada unidad vendida.'
                        : 'Este producto se vende por cantidad.']);
                }
                $units = SerialUnit::whereIn('id', $serials)->where('branch_id', $branch->id)
                    ->where('product_id', $product->id)->whereNull('sale_line_id')->get();
                if ($units->count() !== count($serials)) {
                    throw ValidationException::withMessages(["lines.$index.serial_unit_ids" => 'Alguna serie ya fue vendida o pertenece a otro producto o sucursal.']);
                }
                $total += $product->price_cents * $line['quantity'];
                $lines[] = [$product, $stock, (int) $line['quantity'], $units];
            }

            $sale = Sale::create([
                'branch_id' => $branch->id, 'user_id' => $request->user()->id,
                'customer_id' => $customer?->id, 'customer' => $customer?->name ?? ($data['customer'] ?? null),
                'total_cents' => $total,
            ]);
            foreach ($lines as [$product, $stock, $quantity, $units]) {
                $detail = $sale->lines()->create([
                    'product_id' => $product->id, 'quantity' => $quantity, 'unit_price_cents' => $product->price_cents,
                ]);
                foreach ($units as $unit) {
                    $unit->update(['sale_line_id' => $detail->id]);
                }
                $inventory->change($stock, $product, -$quantity);
            }

            return $sale->load(['branch:id,code,name', 'lines.product:id,sku,name', 'lines.serialUnits:id,sale_line_id,serial']);
        }, 3);

        return new JsonResource($sale);
    }
}
