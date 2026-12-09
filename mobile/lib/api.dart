import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Backend address.
/// - Android emulator: http://10.0.2.2:8000 (default)
/// - Real phone / other: flutter run --dart-define=API_URL=http://192.168.x.x:8000
const String apiUrl =
    String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:8000');

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class Api {
  static const _tokenKey = 'auth_token';

  static Map<String, String> _headers([String? token]) => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> _saveToken(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null) {
      await prefs.remove(_tokenKey);
    } else {
      await prefs.setString(_tokenKey, token);
    }
  }

  /// Turns a Lumen error response into a readable message.
  static String _errorMessage(http.Response res) {
    try {
      final body = jsonDecode(res.body);
      if (body is Map && body['message'] is String) return body['message'];
      // Validation errors: {"email": ["..."], "password": ["..."]}
      if (body is Map && body.isNotEmpty) {
        return body.values
            .expand((v) => v is List ? v : [v])
            .map((e) => e.toString())
            .join('\n');
      }
    } catch (_) {}
    return 'Request failed (${res.statusCode})';
  }

  static Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final res = await http.post(
      Uri.parse('$apiUrl/api/register'),
      headers: _headers(),
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      }),
    );
    if (res.statusCode != 201) throw ApiException(_errorMessage(res));
  }

  static Future<void> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$apiUrl/api/login'),
      headers: _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode != 200) throw ApiException(_errorMessage(res));
    final token = jsonDecode(res.body)['token'] as String;
    await _saveToken(token);
  }

  /// Returns {"message": "Hello World", "user": {...}}.
  static Future<Map<String, dynamic>> hello() async {
    final token = await getToken();
    final res = await http.get(
      Uri.parse('$apiUrl/api/hello'),
      headers: _headers(token),
    );
    if (res.statusCode == 401) {
      await _saveToken(null);
      throw ApiException('Session expired. Please log in again.');
    }
    if (res.statusCode != 200) throw ApiException(_errorMessage(res));
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<void> logout() async {
    final token = await getToken();
    try {
      await http.post(
        Uri.parse('$apiUrl/api/logout'),
        headers: _headers(token),
      );
    } finally {
      await _saveToken(null);
    }
  }
}
