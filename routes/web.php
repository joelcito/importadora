<?php

use App\Http\Controllers\Admin\RoleController;
use App\Http\Controllers\Admin\SessionController;
use App\Http\Controllers\Admin\UserController;
use App\Http\Controllers\InventoryController;
use App\Http\Controllers\ProductController;
use App\Http\Controllers\SaleController;
use App\Http\Controllers\StockEntryController;
use Illuminate\Support\Facades\Route;

Route::prefix('api/v1')->group(function (): void {
    Route::get('csrf', [SessionController::class, 'token']);
    Route::post('login', [SessionController::class, 'store'])->middleware('throttle:10,1');

    Route::middleware(['auth', 'can:manage-administration'])->group(function (): void {
        Route::get('session', [SessionController::class, 'show']);
        Route::patch('users/{user}/restore', [UserController::class, 'restore'])->withTrashed();
        Route::patch('roles/{role}/restore', [RoleController::class, 'restore'])->withTrashed();
        Route::apiResource('users', UserController::class)->except('show');
        Route::apiResource('roles', RoleController::class)->except('show');
        Route::patch('products/{product}/restore', [ProductController::class, 'restore'])->withTrashed();
        Route::apiResource('products', ProductController::class)->except('show');
        Route::apiResource('stock-entries', StockEntryController::class)->only('index', 'store');
        Route::apiResource('sales', SaleController::class)->only('index', 'show', 'store');
        Route::get('inventory', [InventoryController::class, 'index']);
        Route::get('inventory/{product}', [InventoryController::class, 'show'])->withTrashed();
    });

    Route::delete('session', [SessionController::class, 'destroy'])->middleware('auth');
});

Route::view('/', 'welcome')->name('login');
