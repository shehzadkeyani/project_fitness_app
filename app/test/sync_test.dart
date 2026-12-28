@Timeout(Duration(minutes: 3))
library;

import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:fitness_app/data/database.dart';
import 'package:fitness_app/data/open_database.dart';
import 'package:fitness_app/sync/sync_engine.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/testing.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// The app as a later version might be: one more column on a synced table.
class NextVersion extends AppDatabase {
  NextVersion(super.executor);
  @override
  int get schemaVersion => 3;
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) =>
        customStatement('ALTER TABLE measurements ADD COLUMN note TEXT'),
  );
}

/// These run the app's real sync code against the real server and Postgres.
void main() {
  late TestBackend backend;
  late Directory folder;
  Duration serverAhead = Duration.zero;

  setUpAll(() async {
    backend = await TestBackend.start(
      migrations: '../server/migrations',
      now: () => DateTime.now().add(serverAhead),
    );
  });
  tearDownAll(() => backend.stop());
  setUp(() {
    serverAhead = Duration.zero;
    folder = Directory.systemTemp.createTempSync('fitness');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  test('1. log in airplane mode, close, reopen, reconnect: each entry arrives once', () async {
    final user = newId();
    final file = File('${folder.path}/phone.db');
    var phone = Device(backend, user, file: file);
    phone.client.online = false;
    for (var i = 0; i < 25; i++) {
      await phone.weigh(80 + i / 10);
    }
    await phone.engine.syncNow();
    expect(phone.engine.phase.value, SyncPhase.offline);
    await phone.close();

    phone = Device(backend, user, file: file);
    expect(await phone.waiting(), 25);
    await phone.engine.syncNow();
    expect(await phone.waiting(), 0);

    final desktop = Device(backend, user);
    await desktop.engine.syncNow();
    final weights =
        (await desktop.store.watchMeasurements().first)
            .map((m) => m.value)
            .toList()
          ..sort();
    expect(weights, [for (var i = 0; i < 25; i++) 80 + i / 10]);
    await phone.close();
    await desktop.close();
  });

  test(
    '2. phone and desktop edit offline and reconnect in either order',
    () async {
      for (final phoneFirst in [true, false]) {
        final user = newId();
        var clock = DateTime.now().subtract(const Duration(hours: 1));
        DateTime tick() => clock = clock.add(const Duration(seconds: 1));
        final phone = Device(backend, user, now: tick),
            desktop = Device(backend, user, now: tick);
        final shared = await phone.weigh(80), removed = await phone.weigh(70);
        await phone.engine.syncNow();
        await desktop.engine.syncNow();

        await phone.weigh(81, id: shared);
        await desktop.weigh(82, id: shared);
        await phone.store.delete(measurementsTable, removed);
        await desktop.weigh(71, id: removed);
        await phone.weigh(60);
        await desktop.weigh(61);

        for (final d
            in phoneFirst
                ? [phone, desktop, phone]
                : [desktop, phone, desktop]) {
          await d.engine.syncNow();
        }
        final contents = await phone.contents();
        expect(await desktop.contents(), contents);
        final values = (await phone.store.watchMeasurements().first)
            .map((m) => m.value)
            .toSet();
        expect(values, {82.0, 60.0, 61.0});
        await phone.close();
        await desktop.close();
      }
    },
  );

  test('3. a thousand random disconnects lose nothing and repeat nothing', () async {
    final user = newId();
    final random = Random(20261228);
    final devices = [
      for (var i = 0; i < 2; i++) Device(backend, user, random: random),
    ];
    for (final d in devices) {
      d.client.cutChance = 0.5;
    }
    final expected = <String, double>{};
    final deleted = <String>{};
    var step = 0;
    int cuts() => devices.fold(0, (sum, d) => sum + d.client.cuts);
    while (cuts() < 1000) {
      final d = devices[step++ % 2];
      final kg = 50 + step / 100;
      final mine = (await d.store.watchMeasurements().first)
          .map((m) => m.id)
          .toList();
      final action = random.nextInt(10);
      if (action == 0 && mine.isNotEmpty) {
        final id = mine[random.nextInt(mine.length)];
        await d.store.delete(measurementsTable, id);
        deleted.add(id);
      } else if (action < 3 && mine.isNotEmpty) {
        final id = mine[random.nextInt(mine.length)];
        await d.weigh(kg, id: id);
        expected[id] = kg;
      } else {
        expected[await d.weigh(kg)] = kg;
      }
      await d.engine.syncNow();
    }
    for (final d in devices) {
      d.client.cutChance = 0;
    }
    for (final d in [...devices, ...devices]) {
      await d.engine.syncNow();
    }
    expected.removeWhere((id, _) => deleted.contains(id));
    for (final d in devices) {
      expect(await d.waiting(), 0);
      expect({
        for (final m in await d.store.watchMeasurements().first) m.id: m.value,
      }, expected);
    }
    expect(await devices[0].contents(), await devices[1].contents());
    // ignore: avoid_print
    print(
      '${cuts()} disconnects over $step edits, ${expected.length} records kept',
    );
    for (final d in devices) {
      await d.close();
    }
  });

  test('4. updating the app with a full outbox loses nothing', () async {
    final user = newId();
    final file = File('${folder.path}/phone.db');
    var phone = Device(backend, user, file: file);
    phone.client.online = false;
    for (var i = 0; i < 450; i++) {
      await phone.weigh(50 + i / 10);
    }
    await phone.close();
    phone = Device(
      backend,
      user,
      db: NextVersion(openEncrypted(file, testKey)),
    );
    expect(await phone.waiting(), 450);
    await phone.engine.syncNow();
    expect(await phone.waiting(), 0);
    final other = Device(backend, user);
    await other.engine.syncNow();
    expect((await other.store.watchMeasurements().first).length, 450);
    await phone.close();
    await other.close();
  });

  /// Puts [file] back to the tables of the first version, with a goal that has
  /// its one target inside, waiting to be sent.
  Future<String> firstVersion(String user, File file) async {
    final d = Device(backend, user, file: file);
    final goal = await d.store.save(goalsTable, {
      'type': 'lose_fat',
      'target_kind': 'weight',
      'target_value': 79.5,
      'start_value': 87.0,
      'target_date': '2027-06-01',
      'activated_at': formatInstant(
        d.store.now().subtract(const Duration(days: 1)),
      ),
    });
    await d.weigh(86);
    await d.db.customStatement('DROP TABLE targets');
    await d.db.customStatement('PRAGMA user_version = 1');
    await d.close();
    return goal;
  }

  test('updating from the first version keeps the target', () async {
    final user = newId();
    final file = File('${folder.path}/phone.db');
    await firstVersion(user, file);
    final phone = Device(backend, user, file: file);
    expect(await phone.waiting(), 2);
    final goal = (await phone.store.watchGoal().first)!;
    // Asked twice at once, as the screens may do.
    await Future.wait([
      phone.store.moveGoalTarget(goal),
      phone.store.moveGoalTarget(goal),
    ]);
    await phone.engine.syncNow();
    expect(await phone.waiting(), 0);

    final other = Device(backend, user);
    await other.engine.syncNow();
    for (final d in [phone, other]) {
      final target = (await d.targets()).values.single;
      expect(target.kind, 'weight');
      expect((target.startValue, target.targetValue), (87.0, 79.5));
      expect(target.targetDate, '2027-06-01');
      final after = (await d.store.watchGoal().first)!;
      expect((after.id, after.type), (goal.id, 'lose_fat'));
      expect((after.targetKind, after.targetValue), (null, null));
      await d.close();
    }
  });

  test('a device updated later does not undo newer target changes', () async {
    for (final removed in [false, true]) {
      final user = newId();
      final phoneFile = File('${folder.path}/phone$removed.db');
      final laptopFile = File('${folder.path}/laptop$removed.db');
      await firstVersion(user, phoneFile);
      phoneFile.copySync(laptopFile.path);

      final phone = Device(backend, user, file: phoneFile);
      await phone.store.moveGoalTarget((await phone.store.watchGoal().first)!);
      final id = (await phone.targets()).values.single.id;
      if (removed) {
        await phone.store.delete(targetsTable, id);
      } else {
        await phone.aim('weight', 87, 82, id: id);
      }
      await phone.engine.syncNow();

      final laptop = Device(backend, user, file: laptopFile);
      await laptop.store.moveGoalTarget(
        (await laptop.store.watchGoal().first)!,
      );
      await laptop.engine.syncNow();
      await phone.engine.syncNow();
      for (final d in [phone, laptop]) {
        expect((await d.targets()).values.map((t) => t.targetValue), [
          if (!removed) 82.0,
        ]);
        await d.close();
      }
    }
  });

  test('updating reads again what the first version skipped', () async {
    final user = newId();
    final phone = Device(backend, user);
    await phone.aim('shoulders', 112, 117);
    await phone.engine.syncNow();

    final file = File('${folder.path}/laptop.db');
    var laptop = Device(backend, user, file: file);
    await laptop.engine.syncNow();
    // As the first version would be after this sync.
    await laptop.db.customStatement('DROP TABLE targets');
    await laptop.db.customStatement('PRAGMA user_version = 1');
    await laptop.close();
    laptop = Device(backend, user, file: file);
    await laptop.engine.syncNow();
    expect((await laptop.targets()).values.single.targetValue, 117);
    await phone.close();
    await laptop.close();
  });

  test(
    'several targets sync, and the later one for a measure counts',
    () async {
      final user = newId();
      final phone = Device(backend, user), laptop = Device(backend, user);
      await phone.aim('shoulders', 112, 117);
      await phone.aim('belly', 97, 89);
      await phone.aim('custom', 17, 18, label: 'Wrist');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await laptop.aim('belly', 97, 85);
      for (final d in [phone, laptop, phone]) {
        await d.engine.syncNow();
      }
      for (final d in [phone, laptop]) {
        expect(
          {
            for (final e in (await d.targets()).entries)
              e.key.label ?? e.key.kind.wire: e.value.targetValue,
          },
          {'belly': 85.0, 'shoulders': 117.0, 'Wrist': 18.0},
        );
        await d.close();
      }
    },
  );

  test('an edit made while its older version is being sent is kept', () async {
    final user = newId();
    final phone = Device(backend, user);
    final id = await phone.weigh(80);
    final sending = phone.engine.syncNow();
    await phone.weigh(81, id: id);
    await sending;
    await phone.engine.syncNow();
    final other = Device(backend, user);
    await other.engine.syncNow();
    expect((await other.store.watchMeasurements().first).single.value, 81);
    await phone.close();
    await other.close();
  });

  test(
    'the later goal is in use on every device, even with a wrong clock',
    () async {
      final user = newId();
      final phone = Device(
        backend,
        user,
        now: () => DateTime.now().add(const Duration(days: 3)),
      );
      final desktop = Device(backend, user);
      Future<void> choose(Device d, String type) async {
        final current = await d.store.watchGoal().first;
        await d.store.save(goalsTable, {
          'type': type,
          'activated_at': formatInstant(
            nextEditTime(
              d.store.now(),
              current == null ? null : DateTime.parse(current.activatedAt),
            ),
          ),
        });
      }

      await choose(phone, 'lose_fat');
      await phone.engine.syncNow();
      await desktop.engine.syncNow();
      await choose(desktop, 'get_stronger');
      await desktop.engine.syncNow();
      await phone.engine.syncNow();
      for (final d in [phone, desktop]) {
        expect((await d.store.watchGoal().first)!.type, 'get_stronger');
        await d.close();
      }
    },
  );

  test('a refused edit stays on the device with its reason', () async {
    final user = newId();
    final phone = Device(backend, user);
    final id = await phone.weigh(80);
    // Damage it behind the app's back, since the app itself would not save it.
    await phone.db.customStatement(
      "UPDATE measurements SET value = 9999 WHERE id = '$id'",
    );
    await phone.weigh(70);
    await phone.engine.syncNow();
    final entry = (await phone.db.select(phone.db.outbox).get()).single;
    expect(entry.recordId, id);
    expect(entry.error, contains('value'));
    expect((await phone.store.watchMeasurements().first).length, 2);
    await phone.weigh(79, id: id);
    await phone.engine.syncNow();
    expect(await phone.waiting(), 0);
    await phone.close();
  });

  test('a device away for months drops what was deleted meanwhile', () async {
    final user = newId();
    final phone = Device(backend, user), tablet = Device(backend, user);
    final gone = await phone.weigh(80),
        edited = await phone.weigh(81),
        kept = await phone.weigh(82);
    await phone.engine.syncNow();
    await tablet.engine.syncNow();
    await phone.store.delete(measurementsTable, gone);
    await phone.store.delete(measurementsTable, edited);
    await phone.engine.syncNow();
    serverAhead = const Duration(days: 120);
    await backend.store.purge();
    await tablet.weigh(99, id: edited);
    final fresh = await tablet.weigh(83);
    await tablet.engine.syncNow();
    expect(
      (await tablet.store.watchMeasurements().first).map((m) => m.id).toSet(),
      {kept, fresh},
    );
    await phone.close();
    await tablet.close();
  });

  test('a new device receives more than one page', () async {
    final user = newId();
    final phone = Device(backend, user);
    await phone.db.transaction(() async {
      for (var i = 0; i < 1100; i++) {
        await phone.weigh(50 + i / 10);
      }
    });
    await phone.engine.syncNow();
    final desktop = Device(backend, user);
    await desktop.engine.syncNow();
    expect(await desktop.contents(), await phone.contents());
    expect((await desktop.contents()).length, 1101);
    await phone.close();
    await desktop.close();
  });

  test('the database file is unreadable without its key', () async {
    final file = File('${folder.path}/phone.db');
    final phone = Device(backend, newId(), file: file);
    await phone.store.save(measurementsTable, {
      'kind': 'custom',
      'label': 'FindThisText',
      'value': 17.0,
      'measured_on': '2026-12-28',
      'measured_at': '2026-12-28T10:00:00.000Z',
    });
    for (final part in folder.listSync().whereType<File>()) {
      final text = String.fromCharCodes(part.readAsBytesSync());
      expect(text, isNot(contains('FindThisText')));
      expect(text, isNot(contains('CREATE TABLE')));
    }
    await phone.close();
    final wrong = AppDatabase(
      openEncrypted(file, testKey.replaceAll('0', '1')),
    );
    await expectLater(
      wrong.select(wrong.measurements).get(),
      throwsA(anything),
    );
    await wrong.close();
  });
}
