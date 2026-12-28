import 'dart:convert';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/fitness_server.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

// A throwaway key made for this test.
const _privatePem = '''-----BEGIN PRIVATE KEY-----
MIGHAgEAMBMGByqGSM49AgEGCCqGSM49AwEHBG0wawIBAQQgpGoDepMaMWMmgUgb
48MyWjdSmIc76XYJKBElxOxoqSShRANCAASC23cFYu99+uLx6mSzwhSghHXiRUrz
qCieVhTTFMpiTgkn5EakP0LZ6qNDpA5VHNlhZz+V63+EueBKxvwULErs
-----END PRIVATE KEY-----''';
const _publicPem = '''-----BEGIN PUBLIC KEY-----
MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEgtt3BWLvffri8epks8IUoIR14kVK
86gonlYU0xTKYk4JJ+RGpD9C2eqjQ6QOVRzZYWc/let/hLngSsb8FCxK7A==
-----END PUBLIC KEY-----''';
const _issuer = 'https://example.supabase.co/auth/v1';

void main() {
  final user = newId();
  var online = true;
  JwksVerifier verifier() => JwksVerifier(
    Uri.parse('$_issuer/.well-known/jwks.json'),
    issuer: _issuer,
    client: MockClient((_) async {
      if (!online) throw http.ClientException('offline');
      final jwk = ECPublicKey(_publicPem).toJWK(keyID: 'k1')..['alg'] = 'ES256';
      return http.Response(
        jsonEncode({
          'keys': [jwk],
        }),
        200,
      );
    }),
  );
  String sign(
    JWTKey key,
    JWTAlgorithm algorithm, {
    String issuer = _issuer,
    String kid = 'k1',
  }) => JWT(
    {'role': 'authenticated'},
    subject: user,
    issuer: issuer,
    audience: Audience.one('authenticated'),
    header: {'kid': kid},
  ).sign(key, algorithm: algorithm, expiresIn: const Duration(hours: 1));

  setUp(() => online = true);

  test('accepts a token signed by the project', () async {
    expect(
      await verifier().userId(
        sign(ECPrivateKey(_privatePem), JWTAlgorithm.ES256),
      ),
      user,
    );
  });

  test('refuses other issuers, unknown keys and swapped algorithms', () async {
    final v = verifier();
    final key = ECPrivateKey(_privatePem);
    expect(
      await v.userId(
        sign(key, JWTAlgorithm.ES256, issuer: 'https://evil.example'),
      ),
      isNull,
    );
    expect(await v.userId(sign(key, JWTAlgorithm.ES256, kid: 'k2')), isNull);
    // The classic trick: use the public key as a shared secret.
    expect(
      await v.userId(sign(SecretKey(_publicPem), JWTAlgorithm.HS256)),
      isNull,
    );
  });

  test('asks the app to retry when the keys cannot be fetched', () async {
    online = false;
    expect(
      verifier().userId(sign(ECPrivateKey(_privatePem), JWTAlgorithm.ES256)),
      throwsA(isA<KeysUnavailable>()),
    );
  });
}
