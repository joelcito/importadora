<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'role_id' => $this->role_id,
            'role' => RoleResource::make($this->whenLoaded('role')),
            'permissions' => $this->panelPermissions(),
            'deleted_at' => $this->deleted_at,
            'usuario_registro_id' => $this->usuario_registro_id,
            'usuario_modificador_id' => $this->usuario_modificador_id,
            'usuario_eliminador_id' => $this->usuario_eliminador_id,
        ];
    }
}
