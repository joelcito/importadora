<?php

namespace App\Providers;

use App\Models\Role;
use App\Models\User;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        foreach (Role::PERMISSIONS as $permission) {
            Gate::define($permission, fn (User $user): bool => in_array($permission, $user->panelPermissions(), true));
        }

        Gate::define('access-panel', fn (User $user): bool => $user->panelPermissions() !== []);
        Gate::define('read-branches', fn (User $user): bool => $user->panelPermissions() !== []);
        Gate::define('read-categories', fn (User $user): bool => $user->can('manage-catalog'));
        Gate::define('read-customers', fn (User $user): bool => $user->canAny(['manage-customers', 'sell']));
        Gate::define('read-products', fn (User $user): bool => $user->canAny(['manage-catalog', 'view-inventory', 'receive-stock', 'sell']));
        Gate::define('read-series', fn (User $user): bool => $user->canAny(['view-inventory', 'receive-stock', 'sell']));
    }
}
