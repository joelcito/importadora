<?php

namespace App\Http\Controllers;

use App\Models\Customer;
use App\Models\Invoice;
use App\Models\Sale;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Str;

class SaleDocumentController extends Controller
{
    public function receipt(Sale $sale): JsonResource
    {
        $sale->load(['branch:id,code,name', 'lines.product:id,sku,name', 'lines.serialUnits:id,sale_line_id,serial']);
        $receipt = $sale->receipt()->firstOrCreate([], [
            'details' => [
                'sale_id' => $sale->id, 'date' => $sale->created_at->toISOString(),
                'branch' => $sale->branch?->name, 'customer' => $sale->customer,
                'total_cents' => $sale->total_cents,
                'lines' => $sale->lines->map(fn ($line) => [
                    'name' => $line->product->name, 'sku' => $line->product->sku,
                    'quantity' => $line->quantity, 'unit_price_cents' => $line->unit_price_cents,
                    'serials' => $line->serialUnits->pluck('serial')->all(),
                ])->all(),
            ],
        ]);

        return new JsonResource($receipt);
    }

    public function invoice(Sale $sale): JsonResource
    {
        $customer = Customer::withTrashed()->find($sale->customer_id);
        abort_unless(filled($customer?->document), 422, 'La factura requiere un cliente registrado con documento.');

        $endpoint = config('siat.gateway_url');
        $invoice = DB::transaction(function () use ($sale, $endpoint) {
            Sale::whereKey($sale->id)->lockForUpdate()->firstOrFail();
            $invoice = $sale->invoice()->firstOrCreate([], [
                'status' => 'pending',
                'message' => $endpoint ? null : 'Servicio fiscal sin configurar.',
            ]);
            $stale = $invoice->status === 'processing' && $invoice->updated_at->lt(now()->subMinutes(2));
            if ($endpoint && ($invoice->status === 'pending' || $stale)) {
                $invoice->update(['status' => 'processing', 'message' => null]);

                return [$invoice, true];
            }

            return [$invoice, false];
        });
        [$record, $send] = $invoice;
        if (! $send) {
            return new JsonResource($record->refresh());
        }

        $sale->load(['branch:id,code', 'lines.product:id,sku']);
        try {
            $response = Http::acceptJson()->withToken((string) config('siat.gateway_token'))
                ->withHeaders(['Idempotency-Key' => 'importadora-click-sale-'.$sale->id])
                ->withoutRedirecting()->connectTimeout(5)->timeout(20)->post($endpoint, [
                    'sale_id' => $sale->id,
                    'sold_at' => $sale->created_at->toISOString(),
                    'branch' => $sale->branch?->code,
                    'customer' => ['name' => $sale->customer, 'document' => $customer->document],
                    'currency' => 'BOB',
                    'total_cents' => $sale->total_cents,
                    'lines' => $sale->lines->map(fn ($line) => [
                        'sku' => $line->product->sku, 'quantity' => $line->quantity,
                        'unit_price_cents' => $line->unit_price_cents,
                    ])->all(),
                ]);
            $result = $response->json();
            $cuf = $result['cuf'] ?? null;
            $code = $result['reception_code'] ?? null;
            if ($response->successful() && ($result['status'] ?? null) === 'accepted'
                && is_string($cuf) && is_string($code) && filled($cuf) && filled($code)
                && strlen($cuf) <= 128 && strlen($code) <= 128) {
                $record->update(['status' => 'accepted', 'cuf' => $cuf, 'reception_code' => $code]);
            } elseif ($response->successful() && ($result['status'] ?? null) === 'rejected') {
                $message = is_string($result['message'] ?? null) ? $result['message'] : 'El servicio fiscal rechazó la solicitud.';
                $record->update(['status' => 'rejected', 'message' => Str::limit($message, 500)]);
            } else {
                $record->update(['status' => 'pending', 'message' => 'Sin confirmación fiscal. La solicitud puede consultarse o reintentarse.']);
            }
        } catch (ConnectionException) {
            $record->update(['status' => 'pending', 'message' => 'El servicio fiscal no respondió.']);
        }

        return new JsonResource($record->refresh());
    }

    public function invoices(): AnonymousResourceCollection
    {
        return JsonResource::collection(Invoice::latest('id')->paginate(20));
    }

    public function invoiceStatus(Sale $sale): JsonResource
    {
        return new JsonResource($sale->invoice()->firstOrFail());
    }
}
