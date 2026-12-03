<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\RoleResource;
use App\Models\Role;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Response;
use Illuminate\Validation\Rule;

class RoleController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        return RoleResource::collection(Role::query()
            ->when($request->boolean('archived'), fn ($query) => $query->onlyTrashed())
            ->orderBy('name')->paginate(20));
    }

    public function store(Request $request): RoleResource
    {
        return new RoleResource(Role::create($this->validated($request)));
    }

    public function update(Request $request, Role $role): RoleResource
    {
        $this->ensureEditable($role);
        $role->update($this->validated($request, $role));

        return new RoleResource($role);
    }

    public function destroy(Role $role): Response
    {
        $this->ensureEditable($role);
        $role->delete();

        return response()->noContent();
    }

    public function restore(Role $role): RoleResource
    {
        $role->restore();

        return new RoleResource($role);
    }

    private function ensureEditable(Role $role): void
    {
        abort_if($role->name === Role::ADMINISTRATOR, 422, 'El rol Administrador está protegido.');
    }

    private function validated(Request $request, ?Role $role = null): array
    {
        $unique = Rule::unique(Role::class, 'name');

        if ($role) {
            $unique->ignore($role);
        }

        return $request->validate([
            'permissions' => ['sometimes', 'array', 'list', 'max:8'],
            'permissions.*' => ['required', 'distinct', Rule::in(Role::PERMISSIONS)],
            'name' => ['required', 'string', 'max:255', Rule::notIn([Role::ADMINISTRATOR]), $unique],
        ]);
    }
}
