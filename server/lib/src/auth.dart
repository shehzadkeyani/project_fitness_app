import 'dart:convert';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:http/http.dart' as http;

/// Who a sign-in token belongs to. [secondStep] is true when they also
/// confirmed with an authenticator app.
typedef Identity = ({String id, String? email, bool secondStep});

abstract class TokenVerifier {
  /// Checks a sign-in token, and returns null to refuse it.
  Future<Identity?> identify(String token);

  Future<String?> userId(String token) async => (await identify(token))?.id;
}

/// The public keys could not be fetched, so no token can be judged right now.
class KeysUnavailable implements Exception {}

/// Checks Supabase tokens against the project's published public keys.
class JwksVerifier extends TokenVerifier {
  JwksVerifier(this.jwksUrl, {required this.issuer, http.Client? client})
    : _http = client ?? http.Client();

  final Uri jwksUrl;
  final String issuer;
  final http.Client _http;
  Map<String, ({JWTKey key, String algorithm})> _keys = {};
  DateTime _fetchedAt = DateTime.fromMillisecondsSinceEpoch(0);
  Future<void>? _fetching;

  static const _algorithms = {'ES256', 'RS256'};

  @override
  Future<Identity?> identify(String token) async {
    final header = JWT.tryDecode(token)?.header;
    final kid = header?['kid'];
    if (kid is! String) return null;
    final age = DateTime.now().difference(_fetchedAt);
    // Look again hourly, or for an unknown key at most once every 30 seconds.
    if (age > const Duration(hours: 1) ||
        (!_keys.containsKey(kid) && age > const Duration(seconds: 30))) {
      await (_fetching ??= _fetch().whenComplete(() => _fetching = null));
    }
    final known = _keys[kid];
    // The key decides the algorithm, never the token.
    if (known == null || header!['alg'] != known.algorithm) return null;
    return _verify(token, known.key, issuer);
  }

  Future<void> _fetch() async {
    try {
      final response = await _http
          .get(jwksUrl)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) throw KeysUnavailable();
      final body = jsonDecode(response.body) as Map<String, Object?>;
      _keys = {
        for (final k in (body['keys']! as List).cast<Map<String, dynamic>>())
          if (_algorithms.contains(k['alg']) && k['kid'] is String)
            k['kid'] as String: (
              key: JWTKey.fromJWK(k),
              algorithm: k['alg'] as String,
            ),
      };
      _fetchedAt = DateTime.now();
    } catch (_) {
      // Keep using keys we already have. With none, ask the app to retry.
      if (_keys.isEmpty) throw KeysUnavailable();
    }
  }
}

/// Checks tokens signed with a shared secret. For tests only.
class SharedSecretVerifier extends TokenVerifier {
  SharedSecretVerifier(String secret, {this.issuer}) : _key = SecretKey(secret);
  final SecretKey _key;
  final String? issuer;

  @override
  Future<Identity?> identify(String token) async {
    if (JWT.tryDecode(token)?.header?['alg'] != 'HS256') return null;
    return _verify(token, _key, issuer);
  }
}

Identity? _verify(String token, JWTKey key, String? issuer) {
  final jwt = JWT.tryVerify(
    token,
    key,
    issuer: issuer,
    audience: Audience.one('authenticated'),
  );
  final claims = jwt?.payload;
  if (claims is! Map ||
      claims['role'] != 'authenticated' ||
      claims['exp'] is! num) {
    return null;
  }
  final subject = claims['sub'];
  if (!isUuid(subject)) return null;
  final email = claims['email'];
  return (
    id: subject as String,
    email: email is String && email.isNotEmpty ? email : null,
    secondStep: claims['aal'] == 'aal2',
  );
}
