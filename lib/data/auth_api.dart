import 'dart:convert';

import 'package:http/http.dart' as http;

/// Raised when the credentials are refused, kept apart from network errors so
/// the screen can say "wrong email or password" instead of "check your network".
class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => 'AuthException($message)';
}

class AuthSession {
  const AuthSession({required this.token, required this.expiresInSeconds});

  final String token;
  final int expiresInSeconds;
}

/// Signs a user in and hands back the token the store keeps for later calls.
class AuthApi {
  AuthApi({required this.client, required this.baseUrl});

  final http.Client client;
  final String baseUrl;

  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    final response = await client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'email': email.trim(), 'password': password}),
    );

    if (response.statusCode == 401) {
      throw AuthException('البريد أو كلمة المرور غير صحيحة');
    }
    if (response.statusCode != 200) {
      throw AuthException('تعذّر تسجيل الدخول (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['token'] is! String) {
      throw AuthException('ردّ الخادم لا يحتوي رمزًا');
    }

    return AuthSession(
      token: decoded['token'] as String,
      expiresInSeconds: (decoded['expiresIn'] as num?)?.toInt() ?? 0,
    );
  }
}
