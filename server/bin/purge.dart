import 'dart:io';

import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/fitness_server.dart';
import 'package:fitness_server/src/settings.dart';
import 'package:postgres/postgres.dart';

/// Run once a day. Forgets deletions older than 90 days, finishes deleting
/// accounts that an outside service still had, and asks about subscriptions
/// that should have renewed.
///
/// Give it account ids to delete those accounts, which is needed after
/// restoring a backup from before they were deleted.
Future<void> main(List<String> accounts) async {
  final env = Platform.environment;
  final endpoint = endpointFrom(requireEnv('DATABASE_URL'));
  final pool = Pool<void>.withEndpoints([
    endpoint,
  ], settings: PoolSettings(sslMode: sslModeFor(endpoint)));
  final store = SyncStore(pool);
  // The practice shop lives inside the server, so there is nothing to ask.
  final billing = env['BILLING'] == 'practice'
      ? null
      : billingFrom(env, onlyHere: false);
  final removal = AccountRemoval(
    store,
    billing: billing,
    signIn: signInAdminFrom(env),
  );

  final bad = accounts.where((a) => !isUuid(a));
  if (bad.isNotEmpty) {
    stderr.writeln('Not an account id: ${bad.first}');
    exit(64);
  }
  for (final account in accounts) {
    await removal.remove(account);
  }
  final left = await removal.finish();
  var late = 0;
  if (billing != null) {
    for (final user in await store.overdueSubscriptions()) {
      try {
        await store.setSubscription(user, await billing.find(user));
      } on BillingUnavailable {
        late++;
      }
    }
  }
  stdout.writeln('Removed ${await store.purge()} old deletion markers');
  if (left > 0) stdout.writeln('$left account deletions are not finished');
  if (late > 0) stdout.writeln('$late subscriptions could not be checked');
  await pool.close();
  // Lets whoever runs this every day notice.
  if (left + late > 0) exitCode = 1;
}
