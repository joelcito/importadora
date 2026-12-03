<?php

namespace App\Http\Resources;

use App\Models\Role;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class RoleResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'protected' => $this->name === Role::ADMINISTRATOR,
            'permissions' => $this->permissions ?? [],
            'deleted_at' => $this->deleted_at,
            'usuario_registro_id' => $this->usuario_registro_id,
            'usuario_modificador_id' => $this->usuario_modificador_id,
            'usuario_eliminador_id' => $this->usuario_eliminador_id,
        ];
    }
}
