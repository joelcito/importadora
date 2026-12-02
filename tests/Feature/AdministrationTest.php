<?php

namespace Tests\Feature;

use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AdministrationTest extends TestCase
{
    use RefreshDatabase;

    public function test_administration_requires_an_administrator_session(): void
    {
        $this->getJson('/api/v1/users')->assertUnauthorized();

        $user = User::factory()->for(Role::factory())->create();
        $this->postJson('/api/v1/login', [
            'email' => $user->email,
            'password' => 'password',
        ])->assertUnprocessable();

        $this->actingAs($user)->getJson('/api/v1/roles')->assertForbidden();
    }

    public function test_administrator_can_sign_in_with_uppercase_email(): void
    {
        $role = Role::factory()->create(['name' => Role::ADMINISTRATOR]);
        $user = User::factory()->for($role)->create(['email' => 'admin@example.com']);

        $this->postJson('/api/v1/login', [
            'email' => strtoupper($user->email),
            'password' => 'password',
        ])->assertOk()->assertJsonPath('data.id', $user->id)
            ->assertJsonMissingPath('data.password');

        $this->getJson('/api/v1/session')->assertOk()->assertJsonPath('data.role.id', $role->id);
        $this->deleteJson('/api/v1/session')->assertNoContent();
        $this->assertGuest();
    }

    public function test_administrator_can_manage_and_restore_users_and_roles(): void
    {
        $administratorRole = Role::factory()->create(['name' => Role::ADMINISTRATOR]);
        $administrator = User::factory()->for($administratorRole)->create();
        $this->actingAs($administrator);

        $roleId = $this->postJson('/api/v1/roles', ['name' => 'Operador'])
            ->assertCreated()->json('data.id');
        $this->patchJson("/api/v1/roles/$roleId", ['name' => 'Operaciones'])
            ->assertOk()->assertJsonPath('data.name', 'Operaciones');

        $data = [
            'name' => 'Usuario de operaciones',
            'email' => 'operaciones@example.com',
            'password' => 'password123',
            'role_id' => $roleId,
        ];
        $userId = $this->postJson('/api/v1/users', $data)
            ->assertCreated()->assertJsonMissingPath('data.password')->json('data.id');

        unset($data['password']);
        $data['name'] = 'Operaciones';
        $this->patchJson("/api/v1/users/$userId", $data)
            ->assertOk()->assertJsonPath('data.name', 'Operaciones');

        $this->deleteJson("/api/v1/users/$userId")->assertNoContent();
        $this->assertSoftDeleted('users', ['id' => $userId]);
        $this->getJson('/api/v1/users')->assertJsonMissing(['id' => $userId]);
        $this->getJson('/api/v1/users?archived=1')->assertJsonPath('data.0.id', $userId);

        $this->deleteJson("/api/v1/roles/$roleId")->assertNoContent();
        $this->assertSoftDeleted('roles', ['id' => $roleId]);
        $this->getJson('/api/v1/roles?archived=1')->assertJsonPath('data.0.id', $roleId);
        $this->patchJson("/api/v1/roles/$roleId/restore")->assertOk()->assertJsonPath('data.deleted_at', null);
        $this->patchJson("/api/v1/users/$userId/restore")->assertOk()->assertJsonPath('data.deleted_at', null);

        $this->deleteJson("/api/v1/users/$administrator->id")->assertUnprocessable();
        $this->deleteJson("/api/v1/roles/$administratorRole->id")->assertUnprocessable();
    }
}
