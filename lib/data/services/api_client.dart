import "dart:convert";

import "package:flutter/foundation.dart";
import "package:http/http.dart" as http;

typedef TokenProvider = Future<String?> Function();

class ApiException implements Exception {
  const ApiException(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  String toString() => "ApiException($statusCode): $body";
}

class ApiClient {
  ApiClient({required TokenProvider tokenProvider, http.Client? httpClient})
      : _tokenProvider = tokenProvider,
        _http = httpClient ?? http.Client();

  // Override with: flutter run --dart-define=API_BASE_URL=http://<host>:8000
  // Default is the host machine: 10.0.2.2 on the Android emulator, localhost on the iOS simulator.
  static const _baseUrlOverride = String.fromEnvironment("API_BASE_URL");

  static String get baseUrl {
    if (_baseUrlOverride.isNotEmpty) return _baseUrlOverride;
    return defaultTargetPlatform == TargetPlatform.iOS
        ? "http://localhost:8000"
        : "http://10.0.2.2:8000";
  }

  // Version prefix of all backend routes.
  static const _apiPrefix = "/api/v1";

  final TokenProvider _tokenProvider;
  final http.Client _http;

  Future<Map<String, String>> _headers() async {
    final token = await _tokenProvider();
    return {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  Uri _uri(String path) => Uri.parse("$baseUrl$_apiPrefix$path");

  Future<dynamic> get(String path) async {
    final response = await _http.get(_uri(path), headers: await _headers());
    return _decode(response);
  }

  Future<dynamic> post(String path, [Object? body]) async {
    final response = await _http.post(
      _uri(path),
      headers: await _headers(),
      body: body == null ? null : jsonEncode(body),
    );
    return _decode(response);
  }

  Future<dynamic> put(String path, [Object? body]) async {
    final response = await _http.put(
      _uri(path),
      headers: await _headers(),
      body: body == null ? null : jsonEncode(body),
    );
    return _decode(response);
  }

  Future<void> delete(String path) async {
    final response = await _http.delete(_uri(path), headers: await _headers());
    _decode(response);
  }

  static dynamic _decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, response.body);
    }
    return response.body.isEmpty ? null : jsonDecode(response.body);
  }
}