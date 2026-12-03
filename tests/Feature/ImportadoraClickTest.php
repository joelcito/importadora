<?php

namespace Tests\Feature;

use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class ImportadoraClickTest extends TestCase
{
    use RefreshDatabase;

    public function test_inventory_and_serials_are_independent_by_branch(): void
    {
        $this->actingAs(User::factory()->for(Role::factory()->create(['name' => Role::ADMINISTRATOR]))->create());
        $home = $this->getJson('/api/v1/branches?default=1')->assertOk()->assertJsonCount(1, 'data')->json('data.0.id');
        $north = $this->postJson('/api/v1/branches', ['code' => 'NORTE', 'name' => 'Sucursal Norte'])
            ->assertCreated()->json('data.id');
        $this->patchJson("/api/v1/branches/$north", ['code' => 'NORTE', 'name' => 'Sucursal Norte de La Paz'])
            ->assertOk()->assertJsonPath('data.name', 'Sucursal Norte de La Paz');
        $category = $this->postJson('/api/v1/categories', ['name' => 'Computadoras'])
            ->assertCreated()->json('data.id');
        $product = $this->postJson('/api/v1/products', [
            'name' => 'Portátil', 'sku' => 'LAP-001', 'price_cents' => 400000, 'minimum_stock' => 1,
            'category_id' => $category, 'requires_serial' => true,
        ])->assertCreated()->assertJsonPath('data.requires_serial', true)->json('data.id');
        $this->getJson('/api/v1/products?search=LAP-001')->assertJsonPath('data.0.category.name', 'Computadoras');

        $this->postJson('/api/v1/stock-entries', [
            'branch_id' => $north, 'product_id' => $product, 'quantity' => 2, 'serials' => ['SN-01', 'SN-02'],
        ])->assertCreated()->assertJsonPath('data.branch.id', $north);
        $this->postJson('/api/v1/stock-entries', [
            'branch_id' => $home, 'product_id' => $product, 'quantity' => 1, 'serials' => ['sn-01'],
        ])->assertUnprocessable();
        $this->postJson('/api/v1/stock-entries', [
            'branch_id' => $home, 'product_id' => $product, 'quantity' => 1, 'serials' => ['SN-HOME'],
        ])->assertCreated();

        $serial = $this->getJson("/api/v1/series?branch_id=$north&search=SN-01&state=available")
            ->assertOk()->assertJsonCount(1, 'data')->json('data.0.id');
        $lines = ['lines' => [['product_id' => $product, 'quantity' => 1, 'serial_unit_ids' => [$serial]]]];
        $this->postJson('/api/v1/sales', ['branch_id' => $home] + $lines)->assertUnprocessable();
        $sold = $this->postJson('/api/v1/sales', ['branch_id' => $north] + $lines)
            ->assertCreated()->assertJsonPath('data.lines.0.serial_units.0.serial', 'SN-01')->json('data.id');
        $this->postJson('/api/v1/sales', ['branch_id' => $north] + $lines)->assertUnprocessable();

        $this->getJson("/api/v1/inventory/$product?branch_id=$home")->assertJsonPath('product.stock', 1)->assertJsonPath('sales.total', 0);
        $this->getJson("/api/v1/inventory/$product?branch_id=$north")->assertJsonPath('product.stock', 1)->assertJsonPath('sales.total', 1);
        $this->getJson("/api/v1/inventory?branch_id=$north&state=low")->assertJsonPath('data.0.stock', 1);
        $this->getJson("/api/v1/series?branch_id=$north&state=sold")->assertJsonPath('data.0.serial', 'SN-01');
        $this->postJson("/api/v1/sales/$sold/receipt")->assertCreated()->assertJsonPath('data.details.lines.0.serials.0', 'SN-01');
        $this->deleteJson("/api/v1/branches/$north")->assertUnprocessable();
        $this->getJson("/api/v1/reports?branch_id=$north")->assertJsonPath('data.0.sales', 1)->assertJsonPath('data.0.units_received', 2);
    }

    public function test_role_permissions_limit_operations_and_invoice_requires_external_confirmation(): void
    {
        $role = Role::factory()->create(['name' => 'Vendedor', 'permissions' => ['sell', 'manage-customers', 'invoice']]);
        $seller = User::factory()->for($role)->create();
        $admin = User::factory()->for(Role::factory()->create(['name' => Role::ADMINISTRATOR]))->create();
        $id = $this->actingAs($admin)->postJson('/api/v1/products', [
            'name' => 'Cable', 'sku' => 'CBL', 'price_cents' => 2000, 'minimum_stock' => 0,
        ])->assertCreated()->json('data.id');
        $this->postJson('/api/v1/stock-entries', ['product_id' => $id, 'quantity' => 2])->assertCreated();

        $this->postJson('/api/v1/login', ['email' => $seller->email, 'password' => 'password'])
            ->assertOk()->assertJsonPath('data.permissions', ['sell', 'manage-customers', 'invoice']);
        $this->getJson('/api/v1/products')->assertOk();
        $this->postJson('/api/v1/branches', ['code' => 'SUR', 'name' => 'Sur'])->assertForbidden();
        $this->getJson('/api/v1/roles')->assertForbidden();
        $customer = $this->postJson('/api/v1/customers', ['name' => 'Cliente de prueba', 'document' => '123TEST'])
            ->assertCreated()->json('data.id');
        $sale = $this->postJson('/api/v1/sales', [
            'customer_id' => $customer, 'lines' => [['product_id' => $id, 'quantity' => 1]],
        ])->assertCreated()->json('data.id');

        config(['siat.gateway_url' => null]);
        $this->postJson("/api/v1/sales/$sale/invoice")->assertCreated()
            ->assertJsonPath('data.status', 'pending');
        config(['siat.gateway_url' => 'https://fiscal.example.test/recepcion']);
        Http::fake(['fiscal.example.test/*' => Http::response([
            'status' => 'accepted', 'cuf' => 'SIMULATED-CUF', 'reception_code' => 'SIMULATED-RECEPTION',
        ])]);
        $this->postJson("/api/v1/sales/$sale/invoice")->assertOk()
            ->assertJsonPath('data.status', 'accepted');
        $this->postJson("/api/v1/sales/$sale/invoice")->assertOk()
            ->assertJsonPath('data.cuf', 'SIMULATED-CUF');
        Http::assertSentCount(1);
    }
}
