import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'security.dart';
import 'store.dart';

class ServerConfig {
  const ServerConfig({
    required this.jwtSecret,
    this.allowRegistration = true,
    this.allowedOrigins = const [],
    this.maxBodyBytes = 8 * 1024 * 1024,
    this.passwordIterations = Passwords.iterations,
  });
  final String jwtSecret;
  final bool allowRegistration;

  /// Extra browser origins allowed to call the API (same-origin needs none).
  final List<String> allowedOrigins;
  final int maxBodyBytes;
  final int passwordIterations;
}

/// Fixed-window limiter for login/registration attempts per client.
class RateLimiter {
  RateLimiter({this.max = 10, this.window = const Duration(minutes: 1)});
  final int max;
  final Duration window;
  final _hits = <String, (DateTime, int)>{};

  bool allow(String key) {
    final now = DateTime.now();
    final h = _hits[key];
    if (h == null || now.difference(h.$1) > window) {
      if (_hits.length > 10000) _hits.clear();
      _hits[key] = (now, 1);
      return true;
    }
    if (h.$2 >= max) return false;
    _hits[key] = (h.$1, h.$2 + 1);
    return true;
  }
}

/// PBKDF2 takes ~0.5 s; run it off the main isolate so sync stays responsive.
Future<String> _hash(String password, int iterations) => Isolate.run(() => Passwords.hash(password, iterations: iterations));
Future<bool> _verify(String password, String hash) => Isolate.run(() => Passwords.verify(password, hash));

Response _json(Object? body, {int status = 200}) =>
    Response(status, body: jsonEncode(body), headers: {'content-type': 'application/json; charset=utf-8'});

Response _error(int status, String code) => _json({'error': code}, status: status);

class Api {
  Api(this.store, this.config) : jwt = Jwt(config.jwtSecret);
  final SyncStore store;
  final ServerConfig config;
  final Jwt jwt;
  final authLimiter = RateLimiter();
  String? _dummyHash;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Handler get handler {
    final r = Router()
      ..get('/api/health', (Request _) => _json({'ok': true}))
      ..post('/api/auth/register', _register)
      ..post('/api/auth/login', _login)
      ..get('/api/me', _authed(_me))
      ..post('/api/me/password', _authed(_changePassword))
      ..delete('/api/me', _authed(_deleteMe))
      ..get('/api/sync/<collection>', (Request req, String collection) => _authed((req, u) => _pull(req, u, collection))(req))
      ..post('/api/sync/<collection>', (Request req, String collection) => _authed((req, u) => _push(req, u, collection))(req));
    return const Pipeline()
        .addMiddleware(_securityHeaders())
        .addMiddleware(_cors())
        .addMiddleware(_errors())
        .addHandler(r.call);
  }

  // ------------------------------------------------------------ middleware --

  Middleware _securityHeaders() => (inner) => (req) async {
        final res = await inner(req);
        return res.change(headers: {
          'x-content-type-options': 'nosniff',
          'cache-control': 'no-store',
          'referrer-policy': 'no-referrer',
        });
      };

  Middleware _cors() => (inner) => (req) async {
        final origin = req.headers['origin'];
        final allowed = origin != null && config.allowedOrigins.contains(origin);
        final headers = allowed
            ? {
                'access-control-allow-origin': origin,
                'access-control-allow-headers': 'authorization, content-type',
                'access-control-allow-methods': 'GET, POST, DELETE, OPTIONS',
                'access-control-max-age': '600',
                'vary': 'origin',
              }
            : <String, String>{};
        if (req.method == 'OPTIONS') return Response(allowed ? 204 : 403, headers: headers);
        final res = await inner(req);
        return res.change(headers: headers);
      };

  Middleware _errors() => (inner) => (req) async {
        try {
          return await inner(req);
        } on FormatException {
          return _error(400, 'bad_request');
        } catch (e, st) {
          // Never leak internals to clients.
          Zone.current.handleUncaughtError(e, st);
          return _error(500, 'internal');
        }
      };

  Handler _authed(FutureOr<Response> Function(Request, User) body) => (req) async {
        final header = req.headers['authorization'] ?? '';
        if (!header.startsWith('Bearer ')) return _error(401, 'unauthorized');
        final claims = jwt.verify(header.substring(7));
        final user = claims == null ? null : store.userById('${claims['sub']}');
        if (user == null) return _error(401, 'unauthorized');
        // Tokens issued before a password change are invalid.
        if (claims!['pwd'] != _passwordStamp(user)) return _error(401, 'unauthorized');
        return body(req, user);
      };

  Future<Map<String, Object?>> _body(Request req) async {
    final length = req.contentLength;
    if (length != null && length > config.maxBodyBytes) throw const FormatException('too large');
    final bytes = <int>[];
    await for (final chunk in req.read()) {
      bytes.addAll(chunk);
      if (bytes.length > config.maxBodyBytes) throw const FormatException('too large');
    }
    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is! Map<String, Object?>) throw const FormatException('object expected');
    return decoded;
  }

  String _clientKey(Request req) =>
      req.headers['x-forwarded-for']?.split(',').first.trim() ??
      (req.context['shelf.io.connection_info'] as dynamic)?.remoteAddress?.address as String? ??
      'unknown';

  /// Changes whenever the password changes, without exposing the hash.
  String _passwordStamp(User u) => sha256.convert(utf8.encode(u.passwordHash)).toString().substring(0, 12);

  Map<String, Object?> _session(User u) => {
        'token': jwt.sign({'sub': u.id, 'pwd': _passwordStamp(u)}),
        'user': u.toPublicJson(),
        'hasData': store.hasData(u),
      };

  // ------------------------------------------------------------------ auth --

  Future<Response> _register(Request req) async {
    if (!config.allowRegistration) return _error(403, 'registration_closed');
    if (!authLimiter.allow(_clientKey(req))) return _error(429, 'too_many_requests');
    final b = await _body(req);
    final email = '${b['email'] ?? ''}'.trim().toLowerCase();
    final password = '${b['password'] ?? ''}';
    final name = '${b['name'] ?? ''}'.trim();
    if (!_emailPattern.hasMatch(email) || email.length > 200) return _error(400, 'invalid_email');
    if (password.length < 8 || password.length > 200) return _error(400, 'weak_password');
    if (name.length > 100) return _error(400, 'invalid_name');
    if (store.userByEmail(email) != null) return _error(409, 'email_taken');
    final user = store.createUser(email: email, name: name, passwordHash: await _hash(password, config.passwordIterations));
    return _json(_session(user), status: 201);
  }

  Future<Response> _login(Request req) async {
    if (!authLimiter.allow(_clientKey(req))) return _error(429, 'too_many_requests');
    final b = await _body(req);
    final user = store.userByEmail('${b['email'] ?? ''}');
    // Always run one hash so response time doesn't reveal which e-mails exist.
    _dummyHash ??= await _hash('dummy-password', config.passwordIterations);
    final ok = await _verify('${b['password'] ?? ''}', user?.passwordHash ?? _dummyHash!) && user != null;
    if (!ok) return _error(401, 'invalid_credentials');
    return _json(_session(user));
  }

  Response _me(Request req, User u) => _json({'user': u.toPublicJson(), 'hasData': store.hasData(u)});

  Future<Response> _changePassword(Request req, User u) async {
    final b = await _body(req);
    if (!await _verify('${b['current'] ?? ''}', u.passwordHash)) return _error(401, 'invalid_credentials');
    final next = '${b['password'] ?? ''}';
    if (next.length < 8 || next.length > 200) return _error(400, 'weak_password');
    store.setPassword(u.id, await _hash(next, config.passwordIterations));
    return _json(_session(store.userById(u.id)!));
  }

  Future<Response> _deleteMe(Request req, User u) async {
    final b = await _body(req);
    if (!await _verify('${b['password'] ?? ''}', u.passwordHash)) return _error(401, 'invalid_credentials');
    store.deleteUser(u);
    return _json({'deleted': true});
  }

  // ------------------------------------------------------------------ sync --

  Response _pull(Request req, User u, String collection) {
    if (!SyncStore.isKnown(collection)) return _error(404, 'unknown_collection');
    final since = int.tryParse(req.url.queryParameters['since'] ?? '0') ?? 0;
    final r = store.pull(u, collection, since);
    return _json({'records': r.records, 'cursor': r.cursor, 'more': r.more});
  }

  Future<Response> _push(Request req, User u, String collection) async {
    if (!SyncStore.isKnown(collection)) return _error(404, 'unknown_collection');
    final b = await _body(req);
    final records = b['records'];
    if (records is! List || records.length > 500) return _error(400, 'bad_request');
    final r = store.push(u, collection, [for (final x in records) if (x is Map<String, Object?>) x]);
    return _json({'accepted': r.accepted, 'conflicts': r.conflicts, 'rejected': r.rejected});
  }
}
