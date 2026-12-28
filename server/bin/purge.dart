import 'dart:io';

import 'package:fitness_server/fitness_server.dart';
import 'package:fitness_server/src/settings.dart';
import 'package:postgres/postgres.dart';

/// Run once a day: forgets deletions older than 90 days.
Future<void> main() async {
  final endpoint = endpointFrom(requireEnv('DATABASE_URL'));
  final pool = Pool<void>.withEndpoints([
    endpoint,
  ], settings: PoolSettings(sslMode: sslModeFor(endpoint)));
  stdout.writeln(
    'Removed ${await SyncStore(pool).purge()} old deletion markers',
  );
  await pool.close();
}
