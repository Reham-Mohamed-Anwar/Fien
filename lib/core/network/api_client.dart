import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  static const String baseUrl = 'https://dummyjson.com';
  final http.Client _client = http.Client();

  Future<Map<String, dynamic>> get(String endpoint) async {
    final url = Uri.parse('$baseUrl$endpoint');

    try {
      final response = await _client.get(url);

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        return jsonDecode(response.body)
            as Map<String, dynamic>;
      } else {
        throw Exception(
          'Request failed: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}