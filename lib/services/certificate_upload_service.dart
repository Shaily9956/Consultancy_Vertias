import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:my_app/config/base_url.dart';
import 'package:my_app/core/session_manager.dart';

class CertificateUploadResponse {
  const CertificateUploadResponse({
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
      statusCode >= 200 && statusCode < 300 && apiResponseCode == 200;
}

class CertificateService {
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

static Future<CertificateUploadResponse> getCertificate({
    String? token,
  }) async {
    final headers = await _authHeaders(token);
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}candidate-certificate'),
      headers: headers,
    );

    debugPrint(
      '[CertificateService.getCertificate] HTTP ${response.statusCode} | body: ${response.body}',
    );

    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw FormatException(
        'Invalid server response (HTTP ${response.statusCode}).',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw FormatException(
        'Unexpected server response (HTTP ${response.statusCode}).',
      );
    }

    final result = CertificateUploadResponse(
      statusCode: response.statusCode,
      data: decoded,
    );
    debugPrint(
      '[CertificateService.getCertificate] statusCode=${result.statusCode}, response_code=${result.apiResponseCode}, isSuccess=${result.isSuccess}',
    );
    return result;
  }
 
   

  static Future<CertificateUploadResponse> updateCertificate({
    String? token,
    required String feedback,
    String? documentPath,
  }) async {
    final headers = await _authHeaders(token);
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.baseUrl}candidate-certificate-update'),
    );

    request.headers.addAll(headers);
    request.fields['feedback'] = feedback.trim();

    if (documentPath != null && documentPath.isNotEmpty) {
      request.files.add(
        await http.MultipartFile.fromPath('document_new', documentPath),
      );
    }

    final streamedResponse = await request.send();
    final body = await streamedResponse.stream.bytesToString();
    debugPrint(
      '[CertificateService.updateCertificate] HTTP ${streamedResponse.statusCode} | body: $body',
    );

    final dynamic decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      throw FormatException(
        'Invalid server response (HTTP ${streamedResponse.statusCode}).',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw FormatException(
        'Unexpected server response (HTTP ${streamedResponse.statusCode}).',
      );
    }

    final result = CertificateUploadResponse(
      statusCode: streamedResponse.statusCode,
      data: decoded,
    );
    debugPrint(
      '[CertificateService.updateCertificate] statusCode=${result.statusCode}, response_code=${result.apiResponseCode}, isSuccess=${result.isSuccess}',
    );
    return result;
  }
}