import 'dart:async' as async;
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:my_app/config/base_url.dart';
import 'package:my_app/core/session_manager.dart';

import 'package:my_app/services/api_service.dart';

class AuthService {
  static async.Future<http.Response> login({
  required String email,
  required String password,
}) async {
  final response = await http.post(
    Uri.parse('${ApiConfig.baseUrl}login'),
    headers: {
      'Accept': 'application/json',
    },
    body: {
      'email': email,
      'password': password,
    },
  );

  if (response.statusCode >= 200 &&
      response.statusCode < 300) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map) {
        final map = Map<String, dynamic>.from(decoded);

        final dataMap = map['data'] is Map
            ? Map<String, dynamic>.from(map['data'] as Map)
            : null;

        final token = (
          map['token'] ??
          map['access_token'] ??
          dataMap?['token'] ??
          dataMap?['access_token']
        )?.toString().trim();

        if (token != null && token.isNotEmpty) {
          await SessionManager.saveToken(token);
        }

        // Save user information if available
        final user = map['user'] ?? dataMap?['user'];

        if (user is Map) {
          await SessionManager.saveUser(
            Map<String, dynamic>.from(user),
          );
        }
      }
    } catch (e) {
      // Handle unexpected response format
    }
  }

  return response;
}

  static async.Future<bool> isLoggedIn() async {
    final token = await SessionManager.getToken();
    return token != null && token.isNotEmpty;
  }

  static async.Future<String?> logout() async {
    String? warning;
    try {
      final response = await ApiService.post('logout', requiresAuth: true);
      if (!response.isSuccess && response.statusCode != 401) {
        warning =
            'Server logout failed (${response.statusCode}). You have been signed out locally.';
      }
    } catch (error) {
      warning =
          'Server logout failed: $error. You have been signed out locally.';
    }

    await SessionManager.logout();
    return warning;
  }
}