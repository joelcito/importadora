<?php

namespace App\Models;

use App\Models\Concerns\RecordsAuditActors;
use App\Models\Concerns\SoftDeletesWithAuditActors;
use Database\Factories\RoleFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['name', 'permissions'])]
class Role extends Model
{
    /** @use HasFactory<RoleFactory> */
    use HasFactory, RecordsAuditActors, SoftDeletesWithAuditActors;

    public const ADMINISTRATOR = 'Administrador';

    public const PERMISSIONS = [
        'manage-administration', 'manage-catalog', 'manage-customers',
        'view-inventory', 'receive-stock', 'sell', 'invoice', 'view-reports',
    ];

    protected function casts(): array
    {
        return ['permissions' => 'array'];
    }
}
