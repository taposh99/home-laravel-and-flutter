<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class AuthController extends Controller
{
    /** POST /api/register — create an account. */
    public function register(Request $request)
    {
        $data = $this->validate($request, [
            'name'     => 'required|string|max:255',
            'email'    => 'required|email|max:255|unique:users,email',
            'password' => 'required|string|min:6|confirmed',
        ]);

        $user = User::create([
            'name'     => $data['name'],
            'email'    => strtolower($data['email']),
            'password' => Hash::make($data['password']),
        ]);

        return response()->json([
            'message' => 'Registration successful. Please log in.',
            'user'    => $user,
        ], 201);
    }

    /** POST /api/login — returns a bearer token. */
    public function login(Request $request)
    {
        $data = $this->validate($request, [
            'email'    => 'required|email',
            'password' => 'required|string',
        ]);

        $user = User::where('email', strtolower($data['email']))->first();

        if (! $user || ! Hash::check($data['password'], $user->password)) {
            return response()->json(['message' => 'Invalid email or password.'], 401);
        }

        $token = Str::random(60);
        $user->api_token = hash('sha256', $token);
        $user->save();

        return response()->json([
            'token' => $token,
            'user'  => $user,
        ]);
    }

    /** GET /api/hello — protected. */
    public function hello(Request $request)
    {
        $user = $request->user();

        return response()->json([
            'message' => 'Hello World',
            'user'    => $user,
        ]);
    }

    /** POST /api/logout — invalidates the current token. */
    public function logout(Request $request)
    {
        $user = $request->user();
        $user->api_token = null;
        $user->save();

        return response()->json(['message' => 'Logged out.']);
    }
}
