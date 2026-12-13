import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

class ApiException implements Exception {
  ApiException(this.status, this.code);
  final int status;
  final String code;
  @override
  String toString() => 'ApiException($status, $code)';
}

/// HTTP client for the Orvik API. Base URL comes from --dart-define=API_URL
/// (default: local server). The bearer token lives in secure storage; the
/// web build also receives the HttpOnly session cookie from the server.
class Api {
  Api({String? baseUrl, http.Client? client})
      : baseUrl = (baseUrl ??
                const String.fromEnvironment('API_URL',
                    defaultValue: 'http://localhost:8787'))
            .replaceAll(RegExp(r'/$'), ''),
        _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  String? token;

  Map<String, String> get _headers => {
        'content-type': 'application/json',
        if (token != null) 'authorization': 'Bearer $token',
      };

  Json _decode(http.Response res) {
    final body = res.body.isEmpty ? <String, dynamic>{} : jsonDecode(res.body) as Json;
    if (res.statusCode >= 400) {
      throw ApiException(res.statusCode, (body['error'] as String?) ?? 'erro');
    }
    return body;
  }

  Future<Json> get(String path) async =>
      _decode(await _client.get(Uri.parse('$baseUrl$path'), headers: _headers));

  Future<Json> post(String path, [Json body = const {}]) async => _decode(
      await _client.post(Uri.parse('$baseUrl$path'), headers: _headers, body: jsonEncode(body)));

  Future<Json> patch(String path, Json body) async => _decode(await _client
      .patch(Uri.parse('$baseUrl$path'), headers: _headers, body: jsonEncode(body)));

  Future<Json> put(String path, Json body) async => _decode(
      await _client.put(Uri.parse('$baseUrl$path'), headers: _headers, body: jsonEncode(body)));

  Future<Json> uploadPhoto(String path, List<int> bytes, String filename,
      [Map<String, String> fields = const {}]) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl$path'));
    if (token != null) request.headers['authorization'] = 'Bearer $token';
    request.fields.addAll(fields);
    request.files.add(http.MultipartFile.fromBytes('photo', bytes, filename: filename));
    final streamed = await _client.send(request);
    return _decode(await http.Response.fromStream(streamed));
  }

  String mediaUrl(String? path) =>
      path == null || path.isEmpty ? '' : (path.startsWith('http') ? path : '$baseUrl$path');

  Future<({User user, Company? company, String token})> register(
      String companyName, String name, String email, String password) async {
    final res = await post('/api/auth/register', {
      'companyName': companyName, 'name': name, 'email': email, 'password': password,
    });
    token = res['token'] as String;
    return (
      user: User.fromJson(res['user'] as Json),
      company: res['company'] == null ? null : Company.fromJson(res['company'] as Json),
      token: token!,
    );
  }

  Future<({User user, Company? company, String token})> login(
      String email, String password) async {
    final res = await post('/api/auth/login', {'email': email, 'password': password});
    token = res['token'] as String;
    return (
      user: User.fromJson(res['user'] as Json),
      company: res['company'] == null ? null : Company.fromJson(res['company'] as Json),
      token: token!,
    );
  }

  Future<void> forgot(String email) => post('/api/auth/forgot', {'email': email});
  Future<void> logout() async {
    try {
      await post('/api/auth/logout');
    } on Exception {
      // Local sign-out still proceeds when the server is unreachable.
    }
    token = null;
  }
}
