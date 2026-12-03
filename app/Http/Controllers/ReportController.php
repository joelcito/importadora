<?php

namespace App\Http\Controllers;

use App\Models\Branch;
use App\Models\Sale;
use App\Models\StockEntry;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ReportController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $filters = $request->validate([
            'from' => ['nullable', 'date_format:Y-m-d'],
            'to' => ['nullable', 'date_format:Y-m-d', ...($request->filled('from') ? ['after_or_equal:from'] : [])],
            'branch_id' => ['nullable', 'integer', 'exists:branches,id'],
        ]);
        $branches = Branch::withTrashed()
            ->when($filters['branch_id'] ?? null, fn ($query, $id) => $query->whereKey($id));
        $filterDates = function ($query) use ($filters): void {
            if (isset($filters['from'])) {
                $query->whereDate('created_at', '>=', $filters['from']);
            }
            if (isset($filters['to'])) {
                $query->whereDate('created_at', '<=', $filters['to']);
            }
        };
        $sales = Sale::selectRaw('branch_id, COUNT(*) AS sale_count, SUM(total_cents) AS total_cents')
            ->where($filterDates)->groupBy('branch_id')->get()->keyBy('branch_id');
        $entries = StockEntry::selectRaw('branch_id, SUM(quantity) AS units_received')
            ->where($filterDates)->groupBy('branch_id')->get()->keyBy('branch_id');

        return response()->json(['data' => $branches->orderBy('name')->get()->map(fn (Branch $branch) => [
            'id' => $branch->id, 'branch' => $branch->name, 'archived' => $branch->trashed(),
            'sales' => (int) ($sales->get($branch->id)?->sale_count ?? 0),
            'total_cents' => (int) ($sales->get($branch->id)?->total_cents ?? 0),
            'units_received' => (int) ($entries->get($branch->id)?->units_received ?? 0),
        ])]);
    }
}
