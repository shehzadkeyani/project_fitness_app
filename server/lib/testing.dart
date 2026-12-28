/// Helpers for tests that need a real database and a running API.
library;

import 'dart:io';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;

import 'fitness_server.dart';
import 'src/settings.dart';

const testSecret = 'only-for-tests-only-for-tests-only-for-tests';

String testToken(
  String userId, {
  Duration validFor = const Duration(hours: 1),
  String role = 'authenticated',
}) => JWT(
  {'role': role},
  subject: userId,
  audience: Audience.one('authenticated'),
).sign(SecretKey(testSecret), expiresIn: validFor);

/// A fresh database on the server named by `TEST_DATABASE_URL`, with the API
/// in front of it on a free local port.
class TestBackend {
  TestBackend._(
    this.pool,
    this.store,
    this._server,
    this.logs,
    this._admin,
    this._name,
  );

  final Pool<void> pool;
  final SyncStore store;
  final HttpServer _server;
  final List<String> logs;
  final Endpoint _admin;
  final String _name;

  Uri get url => Uri.parse('http://127.0.0.1:${_server.port}');

  static Future<TestBackend> start({
    required String migrations,
    DateTime Function()? now,
    int rateLimit = 1000000,
  }) async {
    final admin = endpointFrom(
      Platform.environment['TEST_DATABASE_URL'] ??
          'postgres://postgres:postgres@127.0.0.1:5432/postgres',
    );
    final name = 'fitness_test_${pid}_${DateTime.now().microsecondsSinceEpoch}';
    const plain = ConnectionSettings(sslMode: SslMode.disable);
    final root = await Connection.open(admin, settings: plain);
    await root.execute('create database $name');
    await root.close();
    final endpoint = Endpoint(
      host: admin.host,
      port: admin.port,
      database: name,
      username: admin.username,
      password: admin.password,
    );
    final db = await Connection.open(endpoint, settings: plain);
    await migrate(db, Directory(migrations));
    await db.close();
    final pool = Pool<void>.withEndpoints(
      [endpoint],
      settings: const PoolSettings(
        sslMode: SslMode.disable,
        maxConnectionCount: 6,
      ),
    );
    final store = SyncStore(pool, now: now);
    final logs = <String>[];
    final Handler api = buildApi(
      store: store,
      verifier: SharedSecretVerifier(testSecret),
      limiter: RateLimiter(limit: rateLimit),
      log: logs.add,
    );
    final server = await io.serve(api, InternetAddress.loopbackIPv4, 0);
    return TestBackend._(pool, store, server, logs, admin, name);
  }

  Future<void> stop() async {
    await _server.close(force: true);
    await pool.close();
    final root = await Connection.open(
      _admin,
      settings: const ConnectionSettings(sslMode: SslMode.disable),
    );
    await root.execute('drop database $_name with (force)');
    await root.close();
  }
}
