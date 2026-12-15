import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'sync_engine.dart';

/// Server address baked in at build time:
///   flutter build apk --dart-define=KALINDAR_API=https://takvim.example.com
/// On the web the app is served by the same server, so its own origin is used.
String defaultServerUrl() {
  const configured = String.fromEnvironment('KALINDAR_API');
  if (configured.isNotEmpty) return normalizeServerUrl(configured);
  if (kIsWeb) return Uri.base.origin;
  return '';
}

String normalizeServerUrl(String url) {
  var u = url.trim();
  if (u.isEmpty) return u;
  if (!u.startsWith('http://') && !u.startsWith('https://')) u = 'https://$u';
  while (u.endsWith('/')) {
    u = u.substring(0, u.length - 1);
  }
  return u;
}

class Session {
  const Session({required this.token, required this.email, required this.name, required this.hasData});
  final String token;
  final String email;
  final String name;
  final bool hasData;
}

/// Error codes returned by the server (`invalid_credentials`, `email_taken`,
/// `weak_password`, `invalid_email`, `registration_closed`,
/// `too_many_requests`) plus `network` for connectivity problems.
class AccountException implements Exception {
  const AccountException(this.code);
  final String code;
  @override
  String toString() => 'AccountException($code)';
}

const _timeout = Duration(seconds: 20);

/// Sign-up / sign-in / account management against the Kalindar server.
class AccountApi {
  AccountApi(String baseUrl, {http.Client? client})
      : baseUrl = normalizeServerUrl(baseUrl),
        _client = client ?? http.Client();
  final String baseUrl;
  final http.Client _client;

  Future<Map<String, dynamic>> _call(String method, String path, {Map<String, Object?>? body, String? token}) async {
    final http.Response res;
    try {
      final req = http.Request(method, Uri.parse('$baseUrl$path'))
        ..headers['content-type'] = 'application/json'
        ..headers['accept'] = 'application/json';
      if (token != null) req.headers['authorization'] = 'Bearer $token';
      if (body != null) req.body = jsonEncode(body);
      res = await http.Response.fromStream(await _client.send(req).timeout(_timeout));
    } on Object catch (_) {
      throw const AccountException('network');
    }
    Map<String, dynamic> decoded;
    try {
      decoded = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } on Object {
      throw const AccountException('network');
    }
    if (res.statusCode >= 400) throw AccountException('${decoded['error'] ?? 'network'}');
    return decoded;
  }

  Session _session(Map<String, dynamic> j) => Session(
        token: j['token'] as String,
        email: (j['user'] as Map)['email'] as String,
        name: (j['user'] as Map)['name'] as String? ?? '',
        hasData: j['hasData'] as bool? ?? false,
      );

  Future<Session> register({required String email, required String password, String name = ''}) async =>
      _session(await _call('POST', '/api/auth/register', body: {'email': email, 'password': password, 'name': name}));

  Future<Session> login({required String email, required String password}) async =>
      _session(await _call('POST', '/api/auth/login', body: {'email': email, 'password': password}));

  Future<Session> changePassword({required String token, required String current, required String password}) async =>
      _session(await _call('POST', '/api/me/password', token: token, body: {'current': current, 'password': password}));

  Future<void> deleteAccount({required String token, required String password}) =>
      _call('DELETE', '/api/me', token: token, body: {'password': password});
}

/// [SyncBackend] for the Kalindar server (see `server/`).
class HttpSyncBackend extends SyncBackend {
  HttpSyncBackend({required String baseUrl, required this.token, http.Client? client})
      : baseUrl = normalizeServerUrl(baseUrl),
        _client = client ?? http.Client();
  final String baseUrl;
  final String token;
  final http.Client _client;

  Map<String, String> get _headers => {
        'authorization': 'Bearer $token',
        'content-type': 'application/json',
        'accept': 'application/json',
      };

  Future<Map<String, dynamic>> _send(Future<http.Response> Function() request) async {
    final http.Response res;
    try {
      res = await request().timeout(_timeout);
    } on Object catch (e) {
      throw SyncNetworkException(e);
    }
    if (res.statusCode == 401) throw const SyncAuthException();
    if (res.statusCode != 200) throw SyncNetworkException('HTTP ${res.statusCode}');
    return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  }

  @override
  Future<PullPage> pull(String collection, String? cursor) async {
    final j = await _send(() => _client.get(Uri.parse('$baseUrl/api/sync/$collection?since=${cursor ?? 0}'), headers: _headers));
    return PullPage(
      [for (final r in j['records'] as List) Map<String, dynamic>.from(r as Map)],
      '${j['cursor']}',
      more: j['more'] as bool? ?? false,
    );
  }

  @override
  Future<PushOutcome> push(String collection, List<SyncRecord> records) async {
    final j = await _send(() => _client.post(
          Uri.parse('$baseUrl/api/sync/$collection'),
          headers: _headers,
          body: jsonEncode({'records': records}),
        ));
    return PushOutcome(serverWins: [
      for (final r in [...j['conflicts'] as List, ...j['rejected'] as List]) Map<String, dynamic>.from(r as Map),
    ]);
  }
}
