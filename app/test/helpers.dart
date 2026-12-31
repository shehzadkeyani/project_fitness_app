import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:fitness_app/data/database.dart';
import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/data/open_database.dart';
import 'package:fitness_app/logic/insights.dart';
import 'package:fitness_app/sync/plan_sync.dart';
import 'package:fitness_app/sync/sync_api.dart';
import 'package:fitness_app/sync/sync_engine.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/testing.dart';
import 'package:http/http.dart' as http;

/// A connection that can be switched off or made to break at random points.
class FlakyClient extends http.BaseClient {
  FlakyClient({Random? random}) : _random = random ?? Random();
  final _inner = http.Client();
  final Random _random;
  bool online = true;

  /// The chance that any one request is cut off.
  double cutChance = 0;
  int cuts = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (!online) throw const SocketException('airplane mode');
    if (_random.nextDouble() >= cutChance) return _inner.send(request);
    cuts++;
    switch (_random.nextInt(3)) {
      case 0: // Never reached the server.
        throw const SocketException('cut before sending');
      case 1: // The server did the work, but the answer was lost.
        await (await _inner.send(request)).stream.drain<void>();
        throw const SocketException('cut before the answer');
      default: // The answer was cut in half.
        final response = await _inner.send(request);
        final bytes = await response.stream.toBytes();
        return http.StreamedResponse(
          Stream.value(bytes.sublist(0, _random.nextInt(bytes.length))),
          response.statusCode,
          headers: {'content-type': 'application/json'},
        );
    }
  }
}

const testKey =
    '00112233445566778899aabbccddeeff00112233445566778899aabbccddeeff';

/// One phone or computer: its own database, connection and clock.
class Device {
  Device._(this.db, this.client, this.store, this.engine, this.api);

  factory Device(
    TestBackend backend,
    String userId, {
    File? file,
    AppDatabase? db,
    DateTime Function()? now,
    Random? random,
  }) {
    final database =
        db ??
        AppDatabase(
          file == null ? NativeDatabase.memory() : openEncrypted(file, testKey),
        );
    final client = FlakyClient(random: random);
    final store = LocalStore(database, userId: userId, now: now);
    final api = SyncApi(
      baseUrl: backend.url,
      client: client,
      token: ({refused}) async => testToken(userId),
    );
    return Device._(database, client, store, SyncEngine(store, api), api);
  }

  final AppDatabase db;
  final FlakyClient client;
  final LocalStore store;
  final SyncEngine engine;
  final SyncApi api;

  /// Only there for tests that ask for it.
  late final plans = PlanSync(store, api, engine);

  Future<String> weigh(double kg, {String? id}) {
    final now = store.now();
    return store.save(measurementsTable, {
      'kind': 'weight',
      'value': kg,
      'measured_on': formatDate(now),
      'measured_at': formatInstant(now),
    }, id: id);
  }

  Future<String> aim(
    String kind,
    double start,
    double target, {
    String? label,
    String? id,
  }) => store.save(targetsTable, {
    'kind': kind,
    'label': label,
    'start_value': start,
    'target_value': target,
    'set_at': formatInstant(store.now()),
  }, id: id);

  Future<Map<SeriesKey, Target>> targets() async =>
      currentTargets(await store.watchTargets().first);

  Future<int> waiting() async => (await db.select(db.outbox).get()).length;

  /// Everything this device holds, for comparing devices.
  Future<Map<String, String>> contents() async => {
    for (final table in syncTables.values)
      for (final row
          in await db.customSelect('SELECT id FROM ${table.name}').get())
        '${table.name}/${row.read<String>('id')}': await _describe(
          table,
          row.read<String>('id'),
        ),
  };

  Future<String> _describe(SyncTable table, String id) async {
    final row = (await store.readRow(table, id))!;
    return '${row.rev} ${formatInstant(row.editedAt)} ${row.data}';
  }

  Future<void> close() async {
    await engine.stop();
    await db.close();
  }
}

/// Puts a database back to the tables of an earlier version of the app.
Future<void> backToVersion(AppDatabase db, int version) async {
  for (final (added, table) in [
    (2, 'targets'),
    (3, 'plans'),
    (3, 'plan_sessions'),
    (3, 'plan_session_items'),
    (3, 'workout_logs'),
    (3, 'workout_sets'),
    (4, 'food_logs'),
    (4, 'favorites'),
    (4, 'custom_foods'),
    (4, 'water_logs'),
    (4, 'meal_plans'),
    (4, 'plan_meals'),
    (5, 'custom_plans'),
    (5, 'custom_plan_workouts'),
    (5, 'custom_plan_exercises'),
    (5, 'custom_plan_foods'),
    (5, 'plan_choices'),
    (5, 'predictions'),
  ]) {
    if (added > version) await db.customStatement('DROP TABLE $table');
  }
  if (version < 8) {
    for (final column in ['country', 'time_zone']) {
      await db.customStatement('ALTER TABLE profiles DROP COLUMN $column');
    }
  }
  if (version < 7) {
    await db.customStatement('ALTER TABLE profiles DROP COLUMN gym_program');
  }
  if (version < 6) {
    for (final column in ['will_renew', 'period']) {
      await db.customStatement('ALTER TABLE entitlements DROP COLUMN $column');
    }
  }
  await db.customStatement('PRAGMA user_version = $version');
}
