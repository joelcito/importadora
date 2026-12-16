<?php

namespace Tests\Unit;

use App\Models\Role;
use App\Models\User;
use PHPUnit\Framework\TestCase;

class RoleTest extends TestCase
{
    public function test_panel_discards_unknown_permissions_for_sales_staff(): void
    {
        $role = new Role(['name' => 'Ventas', 'permissions' => ['root', 'sell']]);
        $user = (new User)->setRelation('role', $role);

        $this->assertSame(['sell'], $user->panelPermissions());
    }
}
