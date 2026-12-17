import 'package:http/http.dart' as http;
import 'package:my_app/config/base_url.dart';

class CertificationService {
  static Future<http.Response> getCertifications() {
    return http.get(Uri.parse('${ApiConfig.baseUrl}certifications'));
  }

  static Future<http.Response> getDetails(String slug) {
    return http.get(Uri.parse('${ApiConfig.baseUrl}certification/$slug'));
  }

  static Future<http.Response> submitConsultation({
    required String name,
    required String email,
    required String mobile,
    required String subject,
    required String message,
  }) {
    return http.post(
      Uri.parse('${ApiConfig.baseUrl}certifications'),
      body: {
        'name': name,
        'email': email,
        'mobile': mobile,
        'subject': subject,
        'message': message,
      },
    );
  }
}
