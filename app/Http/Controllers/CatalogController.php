<?php

namespace App\Http\Controllers;

use App\Models\Branch;
use App\Models\BranchStock;
use App\Models\Category;
use App\Models\Customer;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\Unique;

class CatalogController extends Controller
{
    private const MODELS = [
        'branches' => Branch::class,
        'categories' => Category::class,
        'customers' => Customer::class,
    ];

    public function index(Request $request): AnonymousResourceCollection
    {
        $model = self::MODELS[$request->route('catalog')];
        $search = $request->validate(['search' => ['nullable', 'string', 'max:160']])['search'] ?? '';

        return JsonResource::collection($model::query()
            ->when($request->user()->can($model === Customer::class ? 'manage-customers' : 'manage-catalog')
                && $request->boolean('archived'), fn ($query) => $query->onlyTrashed())
            ->when($model === Branch::class && $request->boolean('default'), fn ($query) => $query->where('code', Branch::DEFAULT_CODE))
            ->when($search !== '', fn ($query) => $query->whereLike('name', '%'.$search.'%'))
            ->orderBy('name')->orderBy('id')->paginate(20));
    }

    public function store(Request $request): JsonResource
    {
        $model = self::MODELS[$request->route('catalog')];

        return new JsonResource($model::create($this->validated($request))->refresh());
    }

    public function update(Request $request, int $id): JsonResource
    {
        $model = self::MODELS[$request->route('catalog')];
        $record = $model::findOrFail($id);
        $data = $this->validated($request, $record);

        abort_if($record instanceof Branch && $record->code === Branch::DEFAULT_CODE
            && $data['code'] !== Branch::DEFAULT_CODE, 422, 'El código de la sucursal principal se conserva.');
        $record->update($data);

        return new JsonResource($record);
    }

    public function destroy(Request $request, int $id): Response
    {
        $model = self::MODELS[$request->route('catalog')];
        DB::transaction(function () use ($model, $id): void {
            $record = $model::lockForUpdate()->findOrFail($id);
            if ($record instanceof Branch) {
                abort_if($record->code === Branch::DEFAULT_CODE, 422, 'La sucursal principal se conserva.');
                abort_if(BranchStock::where('branch_id', $id)->where('quantity', '>', 0)->exists(), 422, 'La sucursal todavía tiene existencias.');
            }
            $record->delete();
        });

        return response()->noContent();
    }

    public function restore(Request $request, int $id): JsonResource
    {
        $model = self::MODELS[$request->route('catalog')];
        $record = $model::onlyTrashed()->findOrFail($id);
        $record->restore();

        return new JsonResource($record);
    }

    private function validated(Request $request, ?Model $record = null): array
    {
        $catalog = $request->route('catalog');
        $rules = ['name' => ['required', 'string', 'max:160']];
        $unique = static function (string $column) use ($catalog, $record): Unique {
            $rule = Rule::unique($catalog, $column);

            return $record ? $rule->ignore($record) : $rule;
        };

        if ($catalog === 'branches') {
            if (is_string($request->input('code'))) {
                $request->merge(['code' => strtoupper($request->input('code'))]);
            }
            $rules += [
                'code' => ['required', 'string', 'max:30', 'regex:/^[A-Z0-9][A-Z0-9._-]*$/', $unique('code')],
                'address' => ['nullable', 'string', 'max:255'],
            ];
        } elseif ($catalog === 'categories') {
            $rules['name'][] = $unique('name');
            $rules['description'] = ['nullable', 'string', 'max:255'];
        } else {
            $rules += [
                'document' => ['nullable', 'string', 'max:40', $unique('document')],
                'email' => ['nullable', 'email', 'max:255'],
                'phone' => ['nullable', 'string', 'max:40'],
            ];
        }

        return $request->validate($rules);
    }
}
