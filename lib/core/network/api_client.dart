import 'dart:convert';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:http/http.dart' as http;
import 'dart:io';

/// The server answered with a non-success status code.
class ApiException implements Exception {
  final int statusCode;
  final String body;

  const ApiException(this.statusCode, this.body);

  /// The explanation sent by the server, or null when there is none.
  String? get message {
    try {
      final message = (jsonDecode(body) as Map<String, dynamic>)['message'];
      return message is String && message.isNotEmpty ? message : null;
    } catch (_) {
      return null;
    }
  }

  @override
  String toString() => 'Request failed: $statusCode - $body';
}

class ApiClient {


  final String baseUrl;
  final http.Client _client;

  final Map<String, String> _cookies = {};
  String? _csrfToken;
  String _csrfHeaderName = 'X-XSRF-TOKEN';

  // Override without editing code: --dart-define=API_BASE_URL=http://<ip>:8080
  static const _configuredUrl = String.fromEnvironment('API_BASE_URL');

  ApiClient({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ??
            (_configuredUrl.isNotEmpty
                ? _configuredUrl
                : defaultTargetPlatform == TargetPlatform.windows
                    ? 'http://localhost:8080'
                    : 'http://192.168.100.7:8080'),
        _client = client ?? http.Client();

  Uri _url(String endpoint) => Uri.parse('$baseUrl$endpoint');

  Map<String, String> _headers({bool withCsrf = false}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (_cookies.isNotEmpty) {
      headers['Cookie'] =
          _cookies.entries.map((e) => '${e.key}=${e.value}').join('; ');
    }

    if (withCsrf && _csrfToken != null) {
      headers[_csrfHeaderName] = _csrfToken!;
    }

    return headers;
  }

  void _captureCookies(http.Response response) {
    final raw = response.headers['set-cookie'];
    if (raw == null || raw.isEmpty) return;

    final cookieParts = raw.split(
      RegExp(r',(?=\s*[^;,=\s]+=[^;,]*)'),
    );

    for (final part in cookieParts) {
      final firstPart = part.trim().split(';').first;
      final separator = firstPart.indexOf('=');

      if (separator <= 0) continue;

      final name = firstPart.substring(0, separator).trim();
      final value = firstPart.substring(separator + 1).trim();

      if (name.isNotEmpty) {
        _cookies[name] = value;
      }
    }
  }

  void _captureCsrf(http.Response response) {
    if (response.body.isEmpty) return;

    try {
      final data = jsonDecode(response.body);

      if (data is Map<String, dynamic>) {
        final cookieToken = _cookies['XSRF-TOKEN'];
        final token = data['token'];
        final headerName = data['headerName'];

        if (cookieToken != null && cookieToken.isNotEmpty) {
          _csrfToken = cookieToken;
        } else if (token is String && token.isNotEmpty) {
          _csrfToken = token;
        }

        if (headerName is String && headerName.isNotEmpty) {
          _csrfHeaderName = headerName;
        }
      }
    } catch (_) {
      // Ignore responses that are not CSRF JSON.
    }
  }

  Future<void> _ensureCsrf() async {
    if (_csrfToken != null) return;

    final response = await _client.get(
      _url('/api/auth/csrf'),
      headers: _headers(),
    );

    _captureCookies(response);
    _captureCsrf(response);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'CSRF initialization failed: ${response.statusCode} - ${response.body}',
      );
    }

    if (_csrfToken == null) {
      throw Exception('CSRF token was not returned by the server.');
    }
  }

  void _checkResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, response.body);
    }
  }

  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await _client.get(
        _url(endpoint),
        headers: _headers(),
      );

      _captureCookies(response);
      if (endpoint == '/api/auth/csrf') {
        _captureCsrf(response);
      }

      _checkResponse(response);
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<List<dynamic>> getList(String endpoint) async {
    try {
      final response = await _client.get(
        _url(endpoint),
        headers: _headers(),
      );

      _captureCookies(response);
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
      await _ensureCsrf();

      final response = await _client.post(
        _url(endpoint),
        headers: _headers(withCsrf: true),
        body: body == null ? null : jsonEncode(body),
      );

      _captureCookies(response);
      _checkResponse(response);

      if (response.body.isEmpty) return {};
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<Map<String, dynamic>> put(
    String endpoint, {
    required Map<String, dynamic> body,
  }) async {
    try {
      await _ensureCsrf();

      final response = await _client.put(
        _url(endpoint),
        headers: _headers(withCsrf: true),
        body: jsonEncode(body),
      );

      _captureCookies(response);
      _checkResponse(response);

      if (response.body.isEmpty) return {};
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<Map<String, dynamic>> patch(String endpoint) async {
    try {
      await _ensureCsrf();

      final response = await _client.patch(
        _url(endpoint),
        headers: _headers(withCsrf: true),
      );

      _captureCookies(response);
      _checkResponse(response);

      if (response.body.isEmpty) return {};
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<void> postVoid(String endpoint) async {
    try {
      await _ensureCsrf();

      final response = await _client.post(
        _url(endpoint),
        headers: _headers(withCsrf: true),
      );

      _captureCookies(response);
      _checkResponse(response);
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<void> delete(String endpoint) async {
    try {
      await _ensureCsrf();

      final response = await _client.delete(
        _url(endpoint),
        headers: _headers(withCsrf: true),
      );

      _captureCookies(response);
      _checkResponse(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<int> getInt(String endpoint) async {
    try {
      final response = await _client.get(
        _url(endpoint),
        headers: _headers(),
      );

      _captureCookies(response);
      _checkResponse(response);

      return int.parse(response.body.trim());
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }
Future<Map<String, dynamic>> uploadFile(
  String endpoint, {
  required File file,
}) async {
  try {
    await _ensureCsrf();

    final request = http.MultipartRequest(
      'POST',
      _url(endpoint),
    );

    request.headers['Accept'] = 'application/json';

    if (_cookies.isNotEmpty) {
      request.headers['Cookie'] =
          _cookies.entries.map((e) => '${e.key}=${e.value}').join('; ');
    }

    if (_csrfToken != null) {
      request.headers[_csrfHeaderName] = _csrfToken!;
    }

    request.files.add(
      await http.MultipartFile.fromPath('file', file.path),
    );

    final streamedResponse = await _client.send(request);
    final response = await http.Response.fromStream(streamedResponse);

    _captureCookies(response);
    _checkResponse(response);

    if (response.body.isEmpty) return {};

    return jsonDecode(response.body) as Map<String, dynamic>;
  } catch (e) {
    throw Exception('Image Upload Error: $e');
  }
}
  void dispose() {
    _client.close();
  }
}




