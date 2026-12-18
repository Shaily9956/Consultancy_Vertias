import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:my_app/config/base_url.dart';
import 'package:my_app/core/session_manager.dart';

class ProfileApiResponse {
  const ProfileApiResponse({
    required this.statusCode,
    required this.data,
  });

  final int statusCode;
  final Map<String, dynamic> data;

  int? get apiResponseCode {
    final raw = data['response_code'];
    if (raw is int) return raw;
    return int.tryParse(raw?.toString() ?? '');
  }

  bool get isSuccess =>
      statusCode >= 200 &&
      statusCode < 300 &&
      (apiResponseCode == null || apiResponseCode == 200);
}

class ProfileService {
  static Future<Map<String, String>> _authHeaders([String? token]) async {
    final resolvedToken = token ?? await SessionManager.getToken();
    if (resolvedToken == null || resolvedToken.isEmpty) {
      throw StateError('Session expired. Please login again.');
    }
    return {
      'Accept': 'application/json',
      'Authorization': 'Bearer $resolvedToken',
    };
  }

  static Future<ProfileApiResponse> getProfile({String? token}) async {
    final headers = await _authHeaders(token);
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}candidate-profile'),
      headers: headers,
    );

    debugPrint(
      '[ProfileService.getProfile] HTTP ${response.statusCode} | body: ${response.body}',
    );

    final decoded = _decodeJsonMap(response.body, response.statusCode);
    return ProfileApiResponse(
      statusCode: response.statusCode,
      data: decoded,
    );
  }

  static Future<ProfileApiResponse> updateProfile({
    String? token,
    required String name,
    String? password,
    String? confirmPassword,
    String? photoPath, 
  }) async {
    final headers = await _authHeaders(token);
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.baseUrl}candidate-profile-update'),
    );

    request.headers.addAll(headers);
    request.fields['name'] = name.trim();

    if (password != null && password.isNotEmpty) {
      request.fields['password'] = password;
    }
    if (confirmPassword != null && confirmPassword.isNotEmpty) {
      request.fields['confirm_password'] = confirmPassword;
    }

    if (photoPath != null && photoPath.isNotEmpty) {
      request.files.add(
        await http.MultipartFile.fromPath('candidate_photo', photoPath),
      );
    }

    final streamedResponse = await request.send();
    final body = await streamedResponse.stream.bytesToString();

    debugPrint(
      '[ProfileService.updateProfile] HTTP ${streamedResponse.statusCode} | body: $body',
    );

    final decoded = _decodeJsonMap(body, streamedResponse.statusCode);
    return ProfileApiResponse(
      statusCode: streamedResponse.statusCode,
      data: decoded,
    );
  }

  static Map<String, dynamic> _decodeJsonMap(String body, int statusCode) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      throw FormatException(
        'Invalid server response (HTTP $statusCode).',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw FormatException(
        'Unexpected server response (HTTP $statusCode).',
      );
    }

    return decoded;
  }
}