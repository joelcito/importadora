<?php

namespace App\Models\Concerns;

use Illuminate\Support\Facades\Auth;

trait RecordsAuditActors
{
    protected static function bootRecordsAuditActors(): void
    {
        static::creating(function (self $model): void {
            $model->setAttribute('usuario_registro_id', Auth::id());
        });

        static::updating(function (self $model): void {
            if (($actorId = Auth::id()) !== null) {
                $model->setAttribute('usuario_modificador_id', $actorId);
            }
        });
    }
}
