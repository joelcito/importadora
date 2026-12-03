<?php

use App\Http\Controllers\Admin\RoleController;
use App\Http\Controllers\Admin\SessionController;
use App\Http\Controllers\Admin\UserController;
use App\Http\Controllers\CatalogController;
use App\Http\Controllers\InventoryController;
use App\Http\Controllers\ProductController;
use App\Http\Controllers\ReportController;
use App\Http\Controllers\SaleController;
use App\Http\Controllers\SaleDocumentController;
use App\Http\Controllers\SerialController;
use App\Http\Controllers\StockEntryController;
use Illuminate\Support\Facades\Route;

Route::prefix('api/v1')->group(function (): void {
    Route::get('csrf', [SessionController::class, 'token']);
    Route::post('login', [SessionController::class, 'store'])->middleware('throttle:10,1');

    Route::middleware('auth')->group(function (): void {
        Route::delete('session', [SessionController::class, 'destroy']);
        Route::get('session', [SessionController::class, 'show'])->middleware('can:access-panel');

        Route::middleware('can:manage-administration')->group(function (): void {
            Route::patch('users/{user}/restore', [UserController::class, 'restore'])->withTrashed();
            Route::patch('roles/{role}/restore', [RoleController::class, 'restore'])->withTrashed();
            Route::apiResource('users', UserController::class)->except('show');
            Route::apiResource('roles', RoleController::class)->except('show');
        });

        foreach (['branches' => 'manage-catalog', 'categories' => 'manage-catalog', 'customers' => 'manage-customers'] as $catalog => $permission) {
            Route::get($catalog, [CatalogController::class, 'index'])->defaults('catalog', $catalog)
                ->middleware('can:read-'.$catalog);
            Route::middleware('can:'.$permission)->group(function () use ($catalog): void {
                Route::post($catalog, [CatalogController::class, 'store'])->defaults('catalog', $catalog);
                Route::patch($catalog.'/{id}', [CatalogController::class, 'update'])->whereNumber('id')->defaults('catalog', $catalog);
                Route::delete($catalog.'/{id}', [CatalogController::class, 'destroy'])->whereNumber('id')->defaults('catalog', $catalog);
                Route::patch($catalog.'/{id}/restore', [CatalogController::class, 'restore'])->whereNumber('id')->defaults('catalog', $catalog);
            });
        }

        Route::get('products', [ProductController::class, 'index'])->middleware('can:read-products');
        Route::middleware('can:manage-catalog')->group(function (): void {
            Route::patch('products/{product}/restore', [ProductController::class, 'restore'])->withTrashed();
            Route::apiResource('products', ProductController::class)->only('store', 'update', 'destroy');
        });

        Route::apiResource('stock-entries', StockEntryController::class)->only('index', 'store')->middleware('can:receive-stock');
        Route::apiResource('sales', SaleController::class)->only('index', 'show', 'store')->middleware('can:sell');
        Route::post('sales/{sale}/receipt', [SaleDocumentController::class, 'receipt'])->middleware('can:sell');
        Route::get('sales/{sale}/invoice', [SaleDocumentController::class, 'invoiceStatus'])->middleware('can:invoice');
        Route::post('sales/{sale}/invoice', [SaleDocumentController::class, 'invoice'])->middleware('can:invoice', 'throttle:10,1');
        Route::get('invoices', [SaleDocumentController::class, 'invoices'])->middleware('can:invoice');
        Route::get('series', [SerialController::class, 'index'])->middleware('can:read-series');
        Route::get('inventory', [InventoryController::class, 'index'])->middleware('can:view-inventory');
        Route::get('inventory/{product}', [InventoryController::class, 'show'])->withTrashed()->middleware('can:view-inventory');
        Route::get('reports', [ReportController::class, 'index'])->middleware('can:view-reports');
    });
});

Route::view('/', 'welcome')->name('login');
