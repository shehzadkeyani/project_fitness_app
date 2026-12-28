import 'dart:io';

import 'package:fitness_server/fitness_server.dart';
import 'package:fitness_server/src/settings.dart';
import 'package:postgres/postgres.dart';
import 'package:shelf/shelf_io.dart' as io;

Future<void> main() async {
  final env = Platform.environment;
  final endpoint = endpointFrom(requireEnv('DATABASE_URL'));
  final pool = Pool<void>.withEndpoints(
    [endpoint],
    settings: PoolSettings(
      maxConnectionCount: int.parse(env['DATABASE_POOL'] ?? '8'),
      sslMode: sslModeFor(endpoint),
      idleCheckAfter: const Duration(seconds: 30),
    ),
  );

  // AUTH_URL is https://<project>.supabase.co/auth/v1 in production. Tokens
  // must name it as their issuer.
  final authUrl = requireEnv('AUTH_URL');
  final jwks = env['AUTH_JWKS_URL'] ?? '$authUrl/.well-known/jwks.json';

  final server = await io.serve(
    buildApi(
      store: SyncStore(pool),
      verifier: JwksVerifier(Uri.parse(jwks), issuer: authUrl),
      minimumAppBuild: int.parse(env['MINIMUM_APP_BUILD'] ?? '1'),
      log: stdout.writeln,
    ),
    InternetAddress.anyIPv4,
    int.parse(env['PORT'] ?? '8080'),
  );
  server.autoCompress = true;
  stdout.writeln('Listening on ${server.port}');

  // Cloud Run stops a server with SIGTERM, which Windows cannot listen for.
  // Ctrl+C works everywhere.
  await Future.any([
    ProcessSignal.sigint.watch().first,
    if (!Platform.isWindows) ProcessSignal.sigterm.watch().first,
  ]);
  await server.close();
  await pool.close();
  exit(0);
}
