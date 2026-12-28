import 'dart:convert';

import 'package:fitness_app/auth/auth_service.dart';
import 'package:fitness_app/auth/secret_store.dart';
import 'package:fitness_app/sync/sync_api.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class MemorySecrets implements SecretStore {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> delete(String key) async => values.remove(key);
}

void main() {
  final user = newId();
  late MemorySecrets secrets;
  late List<String> calls;
  var refreshStatus = 200, issued = 0, expiresIn = 3600;

  AuthService service() => AuthService(
    baseUrl: 'https://auth.test',
    publicKey: 'public',
    secrets: secrets,
    client: MockClient((request) async {
      calls.add(request.url.path);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      if (request.url.path == '/token' && refreshStatus != 200) {
        return http.Response('{}', refreshStatus);
      }
      if (request.url.path == '/verify' && !request.body.contains('123456')) {
        return http.Response('{}', 403);
      }
      issued++;
      return http.Response(
        jsonEncode({
          'access_token': 'access$issued',
          'refresh_token': 'refresh$issued',
          'expires_in': expiresIn,
          'user': {'id': user, 'email': 'a@b.co'},
        }),
        200,
      );
    }),
  );

  setUp(() {
    secrets = MemorySecrets();
    calls = [];
    refreshStatus = 200;
    issued = 0;
    expiresIn = 3600;
  });

  test('a wrong code is explained and a right one is remembered', () async {
    final auth = service();
    await expectLater(
      auth.verifyCode('a@b.co', '000000'),
      throwsA(isA<AuthProblem>()),
    );
    await auth.verifyCode('a@b.co', '123456');
    final restored = await service().restore();
    expect((restored!.userId, restored.accessToken), (user, 'access1'));
  });

  test('many calls at once share one refresh', () async {
    expiresIn = 10;
    final auth = service();
    await auth.verifyCode('a@b.co', '123456');
    expiresIn = 3600;
    final tokens = await Future.wait([
      for (var i = 0; i < 5; i++) auth.token(),
    ]);
    expect(tokens.toSet(), {'access2'});
    expect(calls.where((c) => c == '/token'), hasLength(1));
    expect(secrets.values['session'], contains('refresh2'));
  });

  test(
    'a refused token is replaced once, and trouble does not sign anyone out',
    () async {
      final auth = service();
      await auth.verifyCode('a@b.co', '123456');
      expect(await auth.token(refused: 'access1'), 'access2');
      refreshStatus = 503;
      await expectLater(
        auth.token(refused: 'access2'),
        throwsA(isA<Unreachable>()),
      );
      refreshStatus = 400;
      await expectLater(
        auth.token(refused: 'access2'),
        throwsA(isA<SignedOut>()),
      );
      // The person stays known, so their data on this device stays open.
      expect(auth.session, isNotNull);
    },
  );

  test('signing out forgets the session', () async {
    final auth = service();
    await auth.verifyCode('a@b.co', '123456');
    await auth.signOut();
    expect(secrets.values, isEmpty);
    await expectLater(auth.token(), throwsA(isA<SignedOut>()));
  });
}
