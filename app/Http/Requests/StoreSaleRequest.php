<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreSaleRequest extends FormRequest
{
    public function rules(): array
    {
        return [
            'branch_id' => ['nullable', 'integer'],
            'customer_id' => ['nullable', 'integer'],
            'customer' => ['nullable', 'string', 'max:160'],
            'lines' => ['required', 'array', 'list', 'min:1', 'max:50'],
            'lines.*' => ['required', 'array:product_id,quantity,serial_unit_ids'],
            'lines.*.product_id' => ['required', 'integer', 'distinct'],
            'lines.*.serial_unit_ids' => ['nullable', 'array', 'list', 'max:1000'],
            'lines.*.serial_unit_ids.*' => ['required', 'integer', 'distinct'],
            'lines.*.quantity' => ['required', 'integer', 'between:1,100000'],
        ];
    }
}
