<?php

namespace App\Http\Controllers;

use App\Models\SerialUnit;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Resources\Json\JsonResource;

class SerialController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        $data = $request->validate([
            'branch_id' => ['nullable', 'integer'],
            'product_id' => ['nullable', 'integer'],
            'search' => ['nullable', 'string', 'max:120'],
            'state' => ['nullable', 'in:available,sold'],
        ]);

        return JsonResource::collection(SerialUnit::with(['product:id,sku,name', 'branch:id,code,name'])
            ->when($data['branch_id'] ?? null, fn ($query, $id) => $query->where('branch_id', $id))
            ->when($data['product_id'] ?? null, fn ($query, $id) => $query->where('product_id', $id))
            ->when($data['search'] ?? null, fn ($query, $search) => $query->whereLike('serial', '%'.$search.'%'))
            ->when(($data['state'] ?? null) === 'available', fn ($query) => $query->whereNull('sale_line_id'))
            ->when(($data['state'] ?? null) === 'sold', fn ($query) => $query->whereNotNull('sale_line_id'))
            ->latest('id')->paginate(20));
    }
}
