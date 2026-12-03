<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreStockEntryRequest extends FormRequest
{
    public function rules(): array
    {
        return [
            'branch_id' => ['nullable', 'integer'],
            'serials' => ['nullable', 'array', 'list', 'max:1000'],
            'serials.*' => ['required', 'string', 'max:120', 'regex:/^[A-Za-z0-9][A-Za-z0-9._\/-]*$/', 'distinct:ignore_case'],
            'product_id' => ['required', 'integer'],
            'quantity' => ['required', 'integer', 'between:1,100000'],
            'note' => ['nullable', 'string', 'max:255'],
        ];
    }
}
