<?php

namespace App\Providers;

use App\Models\User;
use Illuminate\Support\ServiceProvider;

class AuthServiceProvider extends ServiceProvider
{
    public function register()
    {
        //
    }

    /**
     * Authenticate API requests with "Authorization: Bearer <token>".
     * Only the SHA-256 hash of the token is stored in the database.
     */
    public function boot()
    {
        $this->app['auth']->viaRequest('api', function ($request) {
            $token = $request->bearerToken();

            if (! $token) {
                return null;
            }

            return User::where('api_token', hash('sha256', $token))->first();
        });
    }
}
