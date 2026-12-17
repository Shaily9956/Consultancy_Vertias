import 'package:http/http.dart' as http;
import 'package:my_app/config/base_url.dart';

class TeamService {
  static Future<http.Response> getDetails(String slug) {
    return http.get(Uri.parse('${ApiConfig.baseUrl}team/$slug'));
  }
}
