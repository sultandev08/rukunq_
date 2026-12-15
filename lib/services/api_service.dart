import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';

typedef JsonMap = Map<String, dynamic>;

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiService {
  String? _authToken;

  String? get authToken => _authToken;

  void setToken(String? token) {
    _authToken = token;
  }

  Map<String, String> get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  Future<JsonMap> get(String endpoint) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    final response = await http.get(uri, headers: _headers);
    return _handleResponse(response);
  }

  Future<JsonMap> post(String endpoint, JsonMap body) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    final response = await http.post(
      uri,
      headers: _headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  Future<JsonMap> put(String endpoint, JsonMap body) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    final response = await http.put(
      uri,
      headers: _headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  Future<JsonMap> delete(String endpoint) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    final response = await http.delete(uri, headers: _headers);
    return _handleResponse(response);
  }

  JsonMap _handleResponse(http.Response response) {
    final decoded = response.body.isNotEmpty
        ? jsonDecode(response.body) as JsonMap
        : <String, dynamic>{};

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    throw ApiException(
      decoded['message']?.toString() ?? 'Terjadi kesalahan pada server.',
      response.statusCode,
    );
  }
}