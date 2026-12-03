<?php

namespace App\Models;

use App\Models\Concerns\RecordsAuditActors;
// use Illuminate\Contracts\Auth\MustVerifyEmail;
use App\Models\Concerns\SoftDeletesWithAuditActors;
use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;

#[Fillable(['name', 'email', 'password', 'role_id'])]
#[Hidden(['password', 'remember_token'])]
class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasFactory, Notifiable, RecordsAuditActors, SoftDeletesWithAuditActors;

    public function role(): BelongsTo
    {
        return $this->belongsTo(Role::class);
    }

    public function panelPermissions(): array
    {
        if ($this->isAdministrator()) {
            return Role::PERMISSIONS;
        }

        return array_values(array_intersect($this->role?->permissions ?? [], Role::PERMISSIONS));
    }

    public function isAdministrator(): bool
    {
        return $this->role?->name === Role::ADMINISTRATOR;
    }

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
        ];
    }
}
