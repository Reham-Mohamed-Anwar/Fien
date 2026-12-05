
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  static const String dummyBaseUrl = 'https://dummyjson.com';
  static const String fienBaseUrl = 'http://192.168.1.15:8080';

  final String baseUrl;
  final http.Client _client;

  ApiClient({this.baseUrl = dummyBaseUrl, http.Client? client})
      : _client = client ?? http.Client();

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Uri _url(String endpoint) => Uri.parse('$baseUrl$endpoint');

  void _checkResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Request failed: ${response.statusCode} - ${response.body}',
      );
    }
  }

  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await _client.get(_url(endpoint));
      _checkResponse(response);
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<List<dynamic>> getList(String endpoint) async {
    try {
      final response = await _client.get(_url(endpoint));
      _checkResponse(response);
      return jsonDecode(response.body) as List<dynamic>;
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final response = await _client.post(
        _url(endpoint),
        headers: _headers,
        body: body == null ? null : jsonEncode(body),
      );
      _checkResponse(response);
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<Map<String, dynamic>> put(
    String endpoint, {
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await _client.put(
        _url(endpoint),
        headers: _headers,
        body: jsonEncode(body),
      );
      _checkResponse(response);
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<Map<String, dynamic>> patch(String endpoint) async {
    try {
      final response = await _client.patch(_url(endpoint));
      _checkResponse(response);
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<void> postVoid(String endpoint) async {
    try {
      final response = await _client.post(_url(endpoint));
      _checkResponse(response);
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<void> delete(String endpoint) async {
    try {
      final response = await _client.delete(_url(endpoint));
      _checkResponse(response);
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

Future<int> getInt(String endpoint) async {
  try {
    final response = await _client.get(_url(endpoint));
    _checkResponse(response);
    return int.parse(response.body.trim());
  } catch (e) {
    throw Exception('API Error: $e');
  }
}


  void dispose() {
    _client.close();
  }
}
