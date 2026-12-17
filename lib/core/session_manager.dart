
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../global_notifier.dart' as global;

class SessionManager {
  static const String _userKey = "user_data";
  static const String _tokenKey = "access_token";

  static ValueNotifier<Map<String, dynamic>> get userNotifier =>
      global.userNotifier;

  // Save token
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token.trim());
  }

  // Save user
  static Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user));
    userNotifier.value = user;
  }

  // Save token + user together
  static Future<void> saveUserSession(
    String token,
    Map<String, dynamic> user,
  ) async {
    await saveToken(token);
    await saveUser(user);
  }

  // Get logged user
  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString(_userKey);

    if (userString != null && userString.isNotEmpty) {
      try {
        final decoded = jsonDecode(userString);

        if (decoded is Map) {
          final user = Map<String, dynamic>.from(decoded);
          userNotifier.value = user;
          return user;
        }
      } catch (_) {}
    }

    userNotifier.value = {};
    return null;
  }

  // Get token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey)?.trim();

    if (token == null || token.isEmpty) return null;
    return token;
  }

  static Future<String?> getAccessToken() async {
    return getToken();
  }

  // Check session
  static Future<bool> hasValidSession() async {
    final token = await getToken();
    return token != null;
  }

  // Clear session
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);

    userNotifier.value = {};
  }
}
