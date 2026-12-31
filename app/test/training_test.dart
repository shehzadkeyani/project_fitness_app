@Timeout(Duration(minutes: 2))
library;

import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fake_async/fake_async.dart';
import 'package:fitness_app/data/device_storage_io.dart';
import 'package:fitness_app/data/database.dart';
import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/logic/training.dart';
import 'package:fitness_app/logic/workout_player.dart';
import 'package:fitness_app/sync/content_sync.dart';
import 'package:fitness_app/sync/plan_sync.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/fitness_server.dart'
    show ContentKind, ContentRole;
import 'package:fitness_server/testing.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const settings = {
  'styles': ['gym', 'yoga', 'tai_chi'],
  'plan_days': 5,
  'session_minutes': 45,
  'level': 'intermediate',
};

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test('every picture named in the library is in the app', () {
    final wanted = {for (final e in exerciseLibrary.values) ?e.picture};
    final files = {
      for (final f in Directory('assets/exercises').listSync())
        if (f.path.endsWith('.webp')) f.uri.pathSegments.last,
    };
    expect(files, {
      for (final p in wanted)
        for (var i = 1; i <= 3; i++) '$p-$i.webp',
    });
  });

  group('with a server', () {
    late TestBackend backend;
    late Directory folder;
    late DateTime clock;
    DateTime now() => clock = clock.add(const Duration(milliseconds: 5));

    setUpAll(() async {
      clock = DateTime(2027, 1, 4, 7);
      backend = await TestBackend.start(
        migrations: '../server/migrations',
        now: now,
        // The test's video is only a few bytes, not something to convert.
        ffmpeg: '/nowhere/ffmpeg',
      );
    });
    tearDownAll(() => backend.stop());
    setUp(() {
      clock = DateTime(2027, 1, 4, 7); // a Monday
      folder = Directory.systemTemp.createTempSync('fitness');
    });
    tearDown(() => folder.deleteSync(recursive: true));

    Future<void> until(Future<bool> Function() ready) async {
      for (var i = 0; i < 1000; i++) {
        if (await ready()) return;
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      fail('Took too long');
    }

    Future<void> setUpPerson(Device d) async {
      await d.store.save(profilesTable, {
        'name': 'Sam',
        'birth_month': 4,
        'birth_year': 1990,
        'sex': 'male',
        'height_cm': 178.0,
        'units': 'us',
        ...settings,
      }, id: d.store.userId);
      await d.store.save(goalsTable, {
        'type': 'build_muscle',
        'activated_at': formatInstant(d.store.now()),
      });
    }

    Future<List<PlanSession>> sessions(Device d) =>
        d.store.watchSessions('2027-01-01').first;
    Future<List<PlanItem>> items(Device d, PlanSession s) async => [
      for (final i in await d.store.watchPlanItems('2027-01-01').first)
        if (i.planSessionId == s.id) i,
    ];
    Future<WorkoutPlayer> play(Device d, PlanSession s) async {
      final open = workoutFor(s, await d.store.watchWorkouts().first);
      final id = open?.id ?? await startWorkout(d.store, s);
      return WorkoutPlayer(
        store: d.store,
        workoutId: id,
        items: await items(d, s),
        done: await d.store.setsOf(id),
      );
    }

    Future<void> doSet(WorkoutPlayer p) => p.item!.seconds != null
        ? p.completeSet(seconds: p.item!.seconds)
        : p.completeSet(weightKg: 40, reps: p.item!.reps);

    test('a full week can be trained in airplane mode', () async {
      final user = newId();
      final file = File('${folder.path}/phone.db');
      var phone = Device(backend, user, file: file, now: now);
      phone.plans;
      await setUpPerson(phone);
      await phone.engine.syncNow();
      expect(await sessions(phone), isEmpty, reason: 'health check is first');
      await phone.store.saveLimits(const HealthLimits(areas: {'knees'}));
      await phone.plans.retry();
      await until(() async => (await sessions(phone)).length == 5);

      // No connection from here until the week is over.
      phone.client.online = false;
      final planned = await sessions(phone);
      expect(planned.map((s) => s.kind).toSet(), {
        'strength',
        'yoga',
        'tai_chi',
      });
      var expected = 0;
      for (final (n, session) in planned.indexed) {
        final [y, m, d] = session.day.split('-').map(int.parse).toList();
        clock = DateTime(y, m, d, 18);
        var player = await play(phone, session);
        final blocks = player.items.map((i) => i.block).toSet();
        expect(blocks, {'warm_up', 'main', 'cool_down'});
        for (final i in player.items) {
          expect(exerciseOf(i)!.strains, isNot(contains('knees')));
        }
        while (player.item != null) {
          // The app is closed in the middle of the first workout.
          if (n == 0 && expected == 7) {
            final at = player.item!.id, set = player.nextSet;
            player.dispose();
            await phone.close();
            phone = Device(backend, user, file: file, now: now);
            phone.plans;
            phone.client.online = false;
            player = await play(phone, session);
            expect((player.item!.id, player.nextSet), (at, set));
          }
          await doSet(player);
          expected++;
          clock = clock.add(const Duration(minutes: 1));
        }
        await endWorkout(
          phone.store,
          (await phone.store.watchWorkouts().first).first,
          endedAt: phone.store.now(),
          rating: 'right',
        );
        player.dispose();
        await phone.engine.syncNow();
      }
      expect(await phone.waiting(), expected + 5);

      phone.client.online = true;
      clock = DateTime(2027, 1, 11, 7);
      await phone.engine.syncNow();
      expect(await phone.waiting(), 0);
      // The new week is planned at once.
      await until(() async => (await sessions(phone)).length == 10);

      final desktop = Device(backend, user, now: now);
      await desktop.engine.syncNow();
      final sets = await desktop.store.watchSets('2027').first;
      expect(sets.length, expected);
      expect(
        sets.map((s) => (s.workoutLogId, s.planItemId, s.setNo)).toSet().length,
        expected,
      );
      final logs = await desktop.store.watchWorkouts().first;
      expect(logs.length, 5);
      expect(logs.every((w) => w.rating == 'right'), isTrue);

      // After a full week at 40 kg, the next one asks for a little more.
      final lift = sets.firstWhere((s) => s.weightKg != null);
      final item = (await desktop.store.watchPlanItems('2027-01-01').first)
          .firstWhere((i) => i.id == lift.planItemId);
      final suggestion = suggestionFor(
        item,
        workoutId: 'next',
        sets: sets,
        workouts: logs,
        units: UnitSystem.metric,
      );
      expect(suggestion.reason, isNotNull);
      await phone.close();
      await desktop.close();
    });

    test(
      'a published change and its video work without a connection',
      () async {
        final phone = Device(backend, newId(), now: now);
        phone.plans;
        await setUpPerson(phone);
        await phone.store.saveLimits(const HealthLimits());
        final content = ContentSync(
          files: ContentFolder(Directory('${folder.path}/content')),
          baseUrl: backend.url,
          client: phone.client,
          store: phone.store,
          sync: phone.engine,
        );
        addTearDown(() => publishExercises(const []));
        await content.load();
        await phone.engine.syncNow();
        await until(() async => (await sessions(phone)).length == 5);
        final item = (await phone.store.watchPlanItems('2027-01-04').first)
            .firstWhere((i) => i.block == 'main');

        const who = (email: contentOwner, role: ContentRole.owner);
        final bytes = [0, 0, 0, 32, ...'ftypisom'.codeUnits];
        final video = await backend.content.addVideo(who, 'a', bytes.length);
        await backend.videos.append(video, 0, Stream.value(bytes));
        await backend.videos.idle;
        await backend.content.videoCredit(
          who,
          video,
          source: 'Filmed by us',
          license: 'Our own video',
        );
        await backend.content.saveDraft(
          who,
          ContentKind.exercise,
          item.exerciseId,
          {
            ...exerciseToJson(builtInExercises[item.exerciseId]!),
            'name': 'A better name',
            'video': video,
          },
        );
        await backend.content.publish(
          who,
          ContentKind.exercise,
          item.exerciseId,
        );

        // A broken download is not mistaken for a video.
        phone.client.cutChance = 1;
        await content.refresh();
        expect(content.videoOf(exerciseOf(item)), isNull);
        phone.client.cutChance = 0;
        await phone.engine.syncNow();
        await until(() async => content.videoOf(exerciseOf(item)) != null);
        expect(content.credits, ['Filmed by us (Our own video)']);
        await content.stop();

        phone.client.online = false;
        publishExercises(const []);
        final reopened = ContentSync(
          files: ContentFolder(Directory('${folder.path}/content')),
          baseUrl: backend.url,
          client: phone.client,
          store: phone.store,
          sync: phone.engine,
        );
        await reopened.load();
        await reopened.refresh();
        expect(exerciseName(item.exerciseId), 'A better name');
        expect(
          File.fromUri(reopened.videoOf(exerciseOf(item))!).readAsBytesSync(),
          bytes,
        );

        // Going back on the server takes it off the device too.
        phone.client.online = true;
        await backend.content.restore(
          who,
          ContentKind.exercise,
          item.exerciseId,
          0,
        );
        await reopened.refresh();
        expect(exerciseOf(item)!.video, isNull);
        expect(
          folder
              .listSync(recursive: true)
              .where((f) => f.path.endsWith('.mp4')),
          isEmpty,
        );
        await reopened.stop();
        await phone.close();
      },
    );

    test('from Friday, next week is ready too', () async {
      clock = DateTime(2027, 1, 8, 9);
      final phone = Device(backend, newId(), now: now);
      phone.plans;
      await setUpPerson(phone);
      await phone.store.saveLimits(const HealthLimits());
      await phone.engine.syncNow();
      await until(
        () async => (await phone.store.watchPlans().first).length == 2,
      );
      expect((await phone.store.watchPlans().first).map((p) => p.weekStart), [
        '2027-01-04',
        '2027-01-11',
      ]);
      await phone.close();
    });

    test('a swap made offline is kept, also when planned again', () async {
      final phone = Device(backend, newId(), now: now);
      phone.plans;
      await setUpPerson(phone);
      await phone.store.saveLimits(const HealthLimits());
      await phone.engine.syncNow();
      await until(() async => (await sessions(phone)).length == 5);
      phone.client.online = false;
      const suits = Suitability(level: 2, gear: {'full_gym'});
      late PlanItem item;
      for (final s in await sessions(phone)) {
        if (s.kind != 'strength') continue;
        item = (await items(phone, s)).firstWhere((i) => i.block == 'main');
        break;
      }
      final other = alternativesTo(exerciseOf(item)!, suits).first;
      await swapExercise(phone.store, item, other);

      // Asked for without a connection, so it waits.
      await phone.plans.replan(PlanKind.workouts);
      expect(await phone.store.watchReplan(PlanKind.workouts).first, isTrue);
      phone.client.online = true;
      clock = clock.add(const Duration(minutes: 5));
      await phone.engine.syncNow();
      await until(
        () async => !await phone.store.watchReplan(PlanKind.workouts).first,
      );
      await until(
        () async => (await phone.store.watchPlanItems('2027-01-01').first).any(
          (i) =>
              i.id != item.id &&
              i.exerciseId == other.id &&
              i.swappedFrom == item.exerciseId,
        ),
      );
      expect(await phone.waiting(), 0);
      await phone.close();
    });

    test('no new plan after the trial, and no endless asking', () async {
      final phone = Device(backend, newId(), now: now);
      phone.plans;
      await setUpPerson(phone);
      await phone.engine.syncNow();
      clock = DateTime(2027, 2, 8, 9);
      await phone.store.saveLimits(const HealthLimits());
      await phone.engine.syncNow();
      await until(
        () async =>
            phone.plans.phaseOf(PlanKind.workouts).value ==
            PlanPhase.needsSubscription,
      );
      await phone.engine.syncNow();
      expect(
        phone.plans.phaseOf(PlanKind.workouts).value,
        PlanPhase.needsSubscription,
      );
      expect(await sessions(phone), isEmpty);
      await phone.close();
    });

    test('updating from version 2 brings plans from other devices', () async {
      final user = newId();
      final file = File('${folder.path}/old.db');
      final phone = Device(backend, user, now: now);
      phone.plans;
      await setUpPerson(phone);
      await phone.store.saveLimits(const HealthLimits());
      await phone.engine.syncNow();
      await until(() async => (await sessions(phone)).length == 5);

      var laptop = Device(backend, user, file: file, now: now);
      await laptop.engine.syncNow();
      await laptop.weigh(80);
      await backToVersion(laptop.db, 2);
      await laptop.close();
      laptop = Device(backend, user, file: file, now: now);
      expect(await laptop.waiting(), 1);
      await laptop.engine.syncNow();
      expect(await laptop.waiting(), 0);
      expect((await sessions(laptop)).length, 5);
      await phone.close();
      await laptop.close();
    });
  });

  group('player', () {
    PlanItem item(
      String id,
      String exercise, {
      String block = 'main',
      int sets = 1,
      int? reps,
      int? seconds,
      int rest = 0,
    }) => PlanItem(
      id: id,
      editedAt: '',
      rev: 1,
      planSessionId: 's',
      block: block,
      position: 0,
      exerciseId: exercise,
      sets: sets,
      reps: reps,
      seconds: seconds,
      restSeconds: rest,
    );
    final [a, b, c, d] = [for (var i = 0; i < 4; i++) newId()];
    final sided = exerciseLibrary.values
        .firstWhere((e) => e.timed && e.eachSide)
        .id;
    final plain = exerciseLibrary.values
        .firstWhere((e) => e.timed && !e.eachSide)
        .id;
    final lift = exerciseLibrary.values
        .firstWhere((e) => e.load == Load.barbell)
        .id;

    void run(
      List<PlanItem> items,
      void Function(FakeAsync time, WorkoutPlayer player, LocalStore store)
      body,
    ) => fakeAsync((time) {
      final db = AppDatabase(NativeDatabase.memory());
      final store = LocalStore(db, userId: newId(), now: timerNow);
      final player = WorkoutPlayer(
        store: store,
        workoutId: newId(),
        items: items,
        done: const [],
      );
      body(time, player, store);
      player.dispose();
      db.close();
      time.elapse(const Duration(seconds: 1));
    }, initialTime: DateTime(2027, 1, 4, 9));

    List<WorkoutSet> saved(FakeAsync time, LocalStore store, WorkoutPlayer p) {
      List<WorkoutSet>? sets;
      store.setsOf(p.workoutId).then((v) => sets = v);
      time.elapse(const Duration(milliseconds: 1));
      return sets!;
    }

    test('holds switch sides and flow into the next one', () {
      run(
        [
          item(a, sided, block: 'warm_up', seconds: 30),
          item(b, plain, seconds: 40),
          item(c, lift, sets: 2, reps: 8, rest: 90),
        ],
        (time, p, store) {
          final ends = <StageKind>[];
          p.onStageEnd = ends.add;
          p.startHold();
          expect(p.stage!.label, 'Get ready');
          time.elapse(const Duration(seconds: 6));
          expect(p.stage!.label, 'First side');
          time.elapse(const Duration(seconds: 31));
          expect(p.stage!.label, 'Switch sides');
          time.elapse(const Duration(seconds: 6));
          expect(p.stage!.label, 'Second side');
          time.elapse(const Duration(seconds: 31));
          expect(p.item!.id, b);
          expect(p.stage!.kind, StageKind.ready);
          time.elapse(const Duration(seconds: 47));
          // A lift waits for the person.
          expect(p.item!.id, c);
          expect(p.stage, isNull);
          expect(ends.length, 6);
          expect(saved(time, store, p).map((s) => s.seconds), [30, 40]);
        },
      );
    });

    test('pausing holds the time, and ending early counts what was held', () {
      run([item(a, plain, seconds: 60), item(b, lift, reps: 5)], (
        time,
        p,
        store,
      ) {
        p.startHold();
        p.endStageEarly();
        time.elapse(const Duration(seconds: 20));
        p.pause();
        time.elapse(const Duration(minutes: 10));
        expect(p.left.inSeconds, 40);
        p.resume();
        time.elapse(const Duration(seconds: 5));
        p.endStageEarly();
        time.elapse(const Duration(seconds: 1));
        expect(saved(time, store, p).single.seconds, 25);
      });
    });

    test('sets rest in between, and a mistake can be taken back', () {
      run(
        [
          item(a, lift, sets: 2, reps: 8, rest: 90),
          item(b, plain, block: 'cool_down', seconds: 30),
          item(c, plain, block: 'cool_down', seconds: 30),
        ],
        (time, p, store) {
          p.completeSet(weightKg: 50, reps: 8);
          // A second tap while the first is being saved does nothing.
          p.completeSet(weightKg: 50, reps: 8);
          time.elapse(const Duration(seconds: 1));
          expect(p.nextSet, 2);
          expect(p.stage!.label, 'Rest');
          p.addRest();
          time.elapse(const Duration(seconds: 100));
          expect(p.stage, isNotNull);
          time.elapse(const Duration(seconds: 6));
          expect(p.stage, isNull);

          p.undoSet(p.items.first, 1);
          time.elapse(const Duration(seconds: 1));
          expect(p.nextSet, 1);
          expect(saved(time, store, p), isEmpty);
          p.completeSet(weightKg: 45, reps: 8);
          time.elapse(const Duration(seconds: 1));
          p.completeSet(weightKg: 45, reps: 8);
          time.elapse(const Duration(seconds: 1));
          expect(p.item!.id, b);
          expect(p.stage!.label, startsWith('Rest, then'));
          time.elapse(const Duration(seconds: 95));
          expect(p.stage, isNull, reason: 'getting to the mat takes time');
          p.skipBlock();
          expect(p.item, isNull);
          expect(saved(time, store, p).length, 2);
        },
      );
    });

    test('a swap changes the exercise under way and keeps the place', () {
      run([item(a, plain, seconds: 30), item(d, lift, reps: 5)], (
        time,
        p,
        store,
      ) {
        p.goTo(1);
        p.updateItems([p.items[0], item(d, plain, seconds: 20)]);
        expect(p.item!.exerciseId, plain);
        p.updateItems(const []);
        expect(p.item!.id, d);
      });
    });
  });
}
