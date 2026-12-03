<?php

namespace App\Models\Concerns;

use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Support\Facades\Auth;

trait SoftDeletesWithAuditActors
{
    use SoftDeletes {
        runSoftDelete as private runLaravelSoftDelete;
    }

    protected function runSoftDelete(): void
    {
        $this->getConnection()->transaction(function (): void {
            $actorId = Auth::id();

            $this->setKeysForSaveQuery($this->newModelQuery())
                ->toBase()->update(['usuario_eliminador_id' => $actorId]);

            $this->setAttribute('usuario_eliminador_id', $actorId);
            $this->syncOriginalAttribute('usuario_eliminador_id');
            $this->runLaravelSoftDelete();
        });
    }
}
