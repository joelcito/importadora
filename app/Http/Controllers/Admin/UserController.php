<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\Role;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Response;
use Illuminate\Validation\Rule;

class UserController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        return UserResource::collection(User::with('role')
            ->when($request->boolean('archived'), fn ($query) => $query->onlyTrashed())
            ->orderBy('id')->paginate(20));
    }

    public function store(Request $request): UserResource
    {
        return new UserResource(User::create($this->validated($request))->load('role'));
    }

    public function update(Request $request, User $user): UserResource
    {
        $data = $this->validated($request, $user);

        if ($this->isProtected($request, $user)) {
            abort_if((int) $data['role_id'] !== $user->role_id, 422, 'Esta cuenta debe conservar el rol Administrador.');
        }

        if ($this->isInitialAdministrator($user)) {
            abort_if($data['email'] !== $user->email, 422, 'El correo del administrador inicial está protegido.');
        }

        if (blank($data['password'] ?? null)) {
            unset($data['password']);
        }

        $user->update($data);

        return new UserResource($user->load('role'));
    }

    public function destroy(Request $request, User $user): Response
    {
        abort_if($this->isProtected($request, $user), 422, 'Esta cuenta de administrador está protegida.');
        $user->delete();

        return response()->noContent();
    }

    public function restore(User $user): UserResource
    {
        $user->restore();

        return new UserResource($user->load('role'));
    }

    private function isProtected(Request $request, User $user): bool
    {
        return $request->user()->is($user) || $this->isInitialAdministrator($user);
    }

    private function isInitialAdministrator(User $user): bool
    {
        return $user->email === strtolower((string) config('auth.bootstrap_admin.email'));
    }

    private function validated(Request $request, ?User $user = null): array
    {
        if (is_string($request->input('email'))) {
            $request->merge(['email' => strtolower($request->input('email'))]);
        }

        $unique = Rule::unique(User::class, 'email');

        if ($user) {
            $unique->ignore($user);
        }

        return $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'max:255', $unique],
            'password' => [$user ? 'nullable' : 'required', 'string', 'min:8', 'max:72'],
            'role_id' => ['required', 'integer', Rule::exists(Role::class, 'id')->withoutTrashed()],
        ]);
    }
}
