import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:my_app/config/base_url.dart';

class TestimonialService {
  static Future<({int statusCode, String body})> submit({
    required String token,
    required String message,
    String? imagePath,
    String? videoPath,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}candidate-testimonials-update');
    final request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });

    request.fields['testimonial_message'] = message.trim();

    if (imagePath != null && imagePath.isNotEmpty) {
      request.files.add(
        await http.MultipartFile.fromPath('image', imagePath),
      );
    }

    if (videoPath != null && videoPath.isNotEmpty) {
      request.files.add(
        await http.MultipartFile.fromPath('video', videoPath),
      );
    }

    final streamedResponse = await request.send();
    final body = await streamedResponse.stream.bytesToString();

    debugPrint(
      '[TestimonialService.submit] HTTP ${streamedResponse.statusCode} | body: $body',
    );

    return (
      statusCode: streamedResponse.statusCode,
      body: body,
    );
  }
}