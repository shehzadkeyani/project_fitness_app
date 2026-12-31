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

  final host = env['HOST'] ?? '0.0.0.0';
  final secondStep = env['CONTENT_SECOND_STEP'] != 'off';
  // Without a second step, only this computer may reach the content manager.
  // A container cannot tell, so docker-compose.yml vouches for its own port.
  final onlyHere =
      (InternetAddress.tryParse(host)?.isLoopback ?? host == 'localhost') ||
      env['PORT_IS_LOCAL'] == 'yes';
  if (!secondStep && !onlyHere) {
    stderr.writeln('CONTENT_SECOND_STEP=off needs HOST=127.0.0.1');
    exit(64);
  }

  // AUTH_URL is https://<project>.supabase.co/auth/v1 in production. Tokens
  // must name it as their issuer.
  final authUrl = requireEnv('AUTH_URL');
  final jwks = env['AUTH_JWKS_URL'] ?? '$authUrl/.well-known/jwks.json';

  final signIn = signInAdminFrom(env);
  if (signIn == null) {
    stderr.writeln(
      'AUTH_ADMIN_KEY is not set, so deleted accounts keep their email '
      'address in the sign-in service',
    );
  }
  final web = Directory.fromUri(Platform.script.resolve('../web/'));

  final content = ContentStore(pool, owner: env['CONTENT_OWNER']);
  final videos = VideoFiles(
    content,
    Directory(env['CONTENT_DIR'] ?? 'content-files'),
  );
  await videos.resume();

  final server = await io.serve(
    buildApi(
      store: SyncStore(pool),
      verifier: JwksVerifier(Uri.parse(jwks), issuer: authUrl),
      content: content,
      foods: FoodStore(pool),
      videos: videos,
      contentSettings: ContentSettings(
        page: web,
        authUrl: authUrl,
        authKey: env['AUTH_PUBLIC_KEY'] ?? '',
        needSecondStep: secondStep,
      ),
      pages: PublicPages(
        web,
        company: env['COMPANY_NAME'],
        address: env['COMPANY_ADDRESS'],
        email: env['SUPPORT_EMAIL'],
        isFinal: env['LEGAL_PAGES'] == 'final',
      ),
      webApp: WebApp(
        // The compiled server has no app next to it, so it needs the setting.
        env['WEB_APP_DIR'] == null
            ? Directory.fromUri(web.uri.resolve('../../app/build/web/'))
            : Directory(env['WEB_APP_DIR']!),
        authUrl: authUrl,
      ),
      billing: billingFrom(env, onlyHere: onlyHere),
      signIn: signIn,
      webhookSecret: env['REVENUECAT_WEBHOOK_SECRET'],
      minimumAppBuild: int.parse(env['MINIMUM_APP_BUILD'] ?? '1'),
      log: stdout.writeln,
    ),
    host,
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
