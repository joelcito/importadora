<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class SaveProductRequest extends FormRequest
{
    protected function prepareForValidation(): void
    {
        if (is_string($this->input('sku'))) {
            $this->merge(['sku' => strtoupper($this->input('sku'))]);
        }
    }

    public function rules(): array
    {
        $unique = Rule::unique('products', 'sku');

        if ($product = $this->route('product')) {
            $unique->ignore($product);
        }

        return [
            'sku' => ['required', 'string', 'max:40', 'regex:/^[A-Z0-9][A-Z0-9._-]*$/', $unique],
            'name' => ['required', 'string', 'max:160'],
            'description' => ['nullable', 'string', 'max:500'],
            'price_cents' => ['required', 'integer', 'between:1,10000000'],
            'category_id' => ['nullable', 'integer', Rule::exists('categories', 'id')->withoutTrashed()],
            'requires_serial' => ['sometimes', 'boolean'],
            'minimum_stock' => ['required', 'integer', 'between:0,100000'],
        ];
    }
}
