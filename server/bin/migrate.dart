import 'dart:io';

import 'package:fitness_server/fitness_server.dart';
import 'package:fitness_server/src/settings.dart';
import 'package:postgres/postgres.dart';

Future<void> main(List<String> args) async {
  final endpoint = endpointFrom(requireEnv('DATABASE_URL'));
  final db = await Connection.open(
    endpoint,
    settings: ConnectionSettings(sslMode: sslModeFor(endpoint)),
  );
  final ran = await migrate(
    db,
    Directory(args.isEmpty ? 'migrations' : args.first),
  );
  stdout.writeln(
    ran.isEmpty ? 'Database is up to date' : 'Applied: ${ran.join(', ')}',
  );
  await db.close();
}
