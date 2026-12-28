import 'dart:io';

import 'package:postgres/postgres.dart';

/// Applies the numbered SQL files in [directory] that have not run yet.
/// Each runs in one transaction, and only one server can migrate at a time.
Future<List<String>> migrate(Connection db, Directory directory) async {
  final files =
      directory
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.sql'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  final ran = <String>[];
  await db.runTx((tx) async {
    await tx.execute(
      "select pg_advisory_xact_lock(hashtext('fitness_migrations'))",
    );
    await tx.execute('''
      create table if not exists public.fitness_migrations (
        name text primary key, applied_at timestamptz not null default now()
      )''');
    // Supabase exposes `public`, so keep its Data API roles out.
    await tx.execute(
      'alter table public.fitness_migrations enable row level security',
    );
    final done = {
      for (final row in await tx.execute(
        'select name from public.fitness_migrations',
      ))
        row[0],
    };
    for (final file in files) {
      final name = file.uri.pathSegments.last;
      if (done.contains(name)) continue;
      await tx.execute(await file.readAsString(), queryMode: QueryMode.simple);
      await tx.execute(
        Sql.named(
          'insert into public.fitness_migrations (name) values (@name)',
        ),
        parameters: {'name': name},
      );
      ran.add(name);
    }
  });
  return ran;
}
