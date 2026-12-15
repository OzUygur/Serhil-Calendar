import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

final _random = Random.secure();

Uint8List randomBytes(int n) => Uint8List.fromList(List.generate(n, (_) => _random.nextInt(256)));

String _b64(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');
List<int> _unb64(String s) => base64Url.decode(base64Url.normalize(s));

/// Constant-time comparison so timing doesn't leak how much of a hash matched.
bool _equal(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}

/// PBKDF2-HMAC-SHA256 password hashing, stored as
/// `pbkdf2$<iterations>$<salt>$<hash>`.
abstract final class Passwords {
  static const iterations = 120000;

  static List<int> _pbkdf2(List<int> password, List<int> salt, int iterations, int length) {
    final hmac = Hmac(sha256, password);
    final out = <int>[];
    var block = 1;
    while (out.length < length) {
      final blockBytes = [...salt, (block >> 24) & 0xff, (block >> 16) & 0xff, (block >> 8) & 0xff, block & 0xff];
      var u = hmac.convert(blockBytes).bytes;
      final t = List<int>.from(u);
      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      out.addAll(t);
      block++;
    }
    return out.sublist(0, length);
  }

  static String hash(String password, {int iterations = iterations}) {
    final salt = randomBytes(16);
    final h = _pbkdf2(utf8.encode(password), salt, iterations, 32);
    return 'pbkdf2\$$iterations\$${_b64(salt)}\$${_b64(h)}';
  }

  static bool verify(String password, String stored) {
    final parts = stored.split(r'$');
    if (parts.length != 4 || parts[0] != 'pbkdf2') return false;
    final iterations = int.tryParse(parts[1]) ?? 0;
    if (iterations < 1) return false;
    final expected = _unb64(parts[3]);
    final actual = _pbkdf2(utf8.encode(password), _unb64(parts[2]), iterations, expected.length);
    return _equal(actual, expected);
  }
}

/// Minimal HS256 JSON Web Tokens.
class Jwt {
  Jwt(String secret) : _hmac = Hmac(sha256, utf8.encode(secret));
  final Hmac _hmac;

  String sign(Map<String, Object?> claims, {Duration ttl = const Duration(days: 90), DateTime? now}) {
    final iat = (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch ~/ 1000;
    final header = _b64(utf8.encode(jsonEncode({'alg': 'HS256', 'typ': 'JWT'})));
    final payload = _b64(utf8.encode(jsonEncode({...claims, 'iat': iat, 'exp': iat + ttl.inSeconds})));
    final sig = _b64(_hmac.convert(utf8.encode('$header.$payload')).bytes);
    return '$header.$payload.$sig';
  }

  /// Returns the claims, or null if the token is malformed, forged or expired.
  Map<String, Object?>? verify(String token, {DateTime? now}) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final expected = _hmac.convert(utf8.encode('${parts[0]}.${parts[1]}')).bytes;
      if (!_equal(expected, _unb64(parts[2]))) return null;
      final header = jsonDecode(utf8.decode(_unb64(parts[0])));
      if (header is! Map || header['alg'] != 'HS256') return null;
      final claims = jsonDecode(utf8.decode(_unb64(parts[1])));
      if (claims is! Map<String, Object?>) return null;
      final exp = claims['exp'];
      final nowSec = (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch ~/ 1000;
      if (exp is! int || exp < nowSec) return null;
      return claims;
    } on FormatException {
      return null;
    }
  }
}
