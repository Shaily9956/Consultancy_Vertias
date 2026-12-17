
import 'dart:convert';
import 'dart:core';
import 'package:http/http.dart' as http;
import '../config/base_url.dart';
import '../core/session_manager.dart';

class ApiResponse {
  final int statusCode;
  final Map<String, dynamic> data;
  final bool isSuccess;

  ApiResponse({
    required this.statusCode,
    required this.data,
    required this.isSuccess,
  });
}

class ApiService {
  static Future<Map<String, String>> _buildHeaders({
    bool requiresAuth = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
    };

    if (requiresAuth) {
      final token = await SessionManager.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  static Future<ApiResponse> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = false,
    bool sendAsJson = false,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
    final headers = await _buildHeaders(requiresAuth: requiresAuth);

    if (sendAsJson) {
      headers['Content-Type'] = 'application/json';
    }

    final response = await http.post(
      uri,
      headers: headers,
      body: body == null
          ? null
          : (sendAsJson ? jsonEncode(body) : body.map((k, v) => MapEntry(k, v.toString()))),
    );

    return _parseResponse(response);
  }

  static Future<ApiResponse> get(
    String endpoint, {
    bool requiresAuth = false,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
    final headers = await _buildHeaders(requiresAuth: requiresAuth);

    final response = await http.get(uri, headers: headers);
    return _parseResponse(response);
  }

  static ApiResponse _parseResponse(http.Response response) {
    Map<String, dynamic> decoded = {};
    if (response.body.isNotEmpty) {
      try {
        final raw = jsonDecode(response.body);
        if (raw is Map<String, dynamic>) {
          decoded = raw;
        } else {
          decoded = {'data': raw};
        }
      } catch (_) {
        decoded = {'message': response.body};
      }
    }

    final ok = response.statusCode >= 200 && response.statusCode < 300;
    return ApiResponse(
      statusCode: response.statusCode,
      data: decoded,
      isSuccess: ok,
    );
  }
}