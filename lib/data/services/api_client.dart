import "dart:convert";

import "package:http/http.dart" as http;

import "current_user.dart";

class ApiException implements Exception {
  const ApiException(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  String toString() => "ApiException($statusCode): $body";
}

class ApiClient {
  ApiClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  // Override with: flutter run --dart-define=API_BASE_URL=http://<host>:8000
  // Default 10.0.2.2 is the host machine as seen from the Android emulator.
  static const baseUrl = String.fromEnvironment(
    "API_BASE_URL",
    defaultValue: "http://10.0.2.2:8000",
  );

  // Version prefix of all backend routes.
  static const _apiPrefix = "/api/v1";

  final http.Client _http;

  Map<String, String> get _headers => {
    "Content-Type": "application/json",
    "X-User-Id": currentUserId,
  };

  Uri _uri(String path) => Uri.parse("$baseUrl$_apiPrefix$path");

  Future<dynamic> get(String path) async {
    final response = await _http.get(_uri(path), headers: _headers);
    _check(response);
    return jsonDecode(response.body);
  }

  Future<void> put(String path, [Object? body]) async {
    final response = await _http.put(
      _uri(path),
      headers: _headers,
      body: body == null ? null : jsonEncode(body),
    );
    _check(response);
  }

  Future<void> delete(String path) async {
    final response = await _http.delete(_uri(path), headers: _headers);
    _check(response);
  }

  static void _check(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, response.body);
    }
  }
}
