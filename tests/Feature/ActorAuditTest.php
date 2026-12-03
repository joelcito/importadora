<?php

namespace Tests\Feature;

use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ActorAuditTest extends TestCase
{
    use RefreshDatabase;

    public function test_create_update_archive_and_restore_record_the_authenticated_actor(): void
    {
        $role = Role::factory()->create(['name' => Role::ADMINISTRATOR]);
        $creator = User::factory()->for($role)->create();
        $editor = User::factory()->for($role)->create();
        $product = [
            'sku' => 'AUDIT-001',
            'name' => 'Prueba de auditoría',
            'price_cents' => 100,
            'minimum_stock' => 0,
        ];

        $id = $this->actingAs($creator)->postJson('/api/v1/products', $product + [
            'usuario_registro_id' => $editor->id,
        ])->assertCreated()->assertJsonPath('data.usuario_registro_id', $creator->id)->json('data.id');

        $product['price_cents'] = 200;
        $this->actingAs($editor)->patchJson("/api/v1/products/$id", $product)
            ->assertOk()->assertJsonPath('data.usuario_modificador_id', $editor->id);

        $this->deleteJson("/api/v1/products/$id")->assertNoContent();
        $this->assertDatabaseHas('products', ['id' => $id, 'usuario_eliminador_id' => $editor->id]);

        $this->actingAs($creator)->patchJson("/api/v1/products/$id/restore")
            ->assertOk()
            ->assertJsonPath('data.deleted_at', null)
            ->assertJsonPath('data.usuario_modificador_id', $creator->id)
            ->assertJsonPath('data.usuario_eliminador_id', $editor->id);
    }

    public function test_entry_and_sale_record_the_actor_in_the_movements_and_in_the_product(): void
    {
        $role = Role::factory()->create(['name' => Role::ADMINISTRATOR]);
        $receiver = User::factory()->for($role)->create();
        $seller = User::factory()->for($role)->create();

        $id = $this->actingAs($receiver)->postJson('/api/v1/products', [
            'sku' => 'AUDIT-002',
            'name' => 'Prueba de inventario',
            'price_cents' => 100,
            'minimum_stock' => 0,
        ])->assertCreated()->json('data.id');

        $this->postJson('/api/v1/stock-entries', ['product_id' => $id, 'quantity' => 9])
            ->assertCreated()->assertJsonPath('data.usuario_registro_id', $receiver->id);

        $this->actingAs($seller)->postJson('/api/v1/sales', [
            'lines' => [['product_id' => $id, 'quantity' => 2]],
        ])->assertCreated()
            ->assertJsonPath('data.usuario_registro_id', $seller->id)
            ->assertJsonPath('data.lines.0.usuario_registro_id', $seller->id);

        $this->assertDatabaseHas('products', [
            'id' => $id,
            'stock' => 7,
            'usuario_registro_id' => $receiver->id,
            'usuario_modificador_id' => $seller->id,
        ]);
    }
}
