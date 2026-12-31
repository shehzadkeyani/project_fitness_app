import 'dart:convert';

import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/testing.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

void main() {
  late TestBackend backend;
  // A Wednesday.
  var now = DateTime.utc(2026, 12, 30, 15);
  late String user;

  setUpAll(() async {
    backend = await TestBackend.start(migrations: 'migrations', now: () => now);
  });
  tearDownAll(() => backend.stop());
  setUp(() {
    now = DateTime.utc(2026, 12, 30, 15);
    user = newId();
  });

  Future<http.Response> post(String path, Object body, {String? as}) =>
      http.post(
        backend.url.resolve(path),
        headers: {'authorization': 'Bearer ${testToken(as ?? user)}'},
        body: jsonEncode(body),
      );

  Future<PushResult> push(
    SyncTable table,
    Map<String, Object?> data, {
    String? id,
    bool deleted = false,
    int baseRev = 0,
  }) async {
    final change = Change(
      changeId: newId(),
      table: table.name,
      id: id ?? newId(),
      deleted: deleted,
      editedAt: now,
      baseRev: baseRev,
      data: data,
    );
    final response = await post('/v1/sync/push', {
      'changes': [change.toJson()],
    });
    expect(response.statusCode, 200, reason: response.body);
    return PushResult.fromJson(
      jsonDecode(response.body) as Map<String, Object?>,
    );
  }

  Future<void> setUpPerson({
    List<String> styles = const ['gym', 'yoga'],
    int days = 4,
    String? program,
    String? id,
  }) async {
    final result = await push(profilesTable, {
      'name': 'Sam',
      'birth_year': 1990,
      'birth_month': 4,
      'sex': 'male',
      'height_cm': 178,
      'units': 'us',
      'styles': styles,
      'plan_days': days,
      'session_minutes': 45,
      'level': 'beginner',
      'equipment': ['full_gym'],
      'gym_program': program,
    }, id: id ?? user);
    expect(result.rejected, isEmpty);
    await push(goalsTable, {
      'type': 'lose_fat',
      'activated_at': formatInstant(now),
    });
  }

  Future<http.Response> weekly(
    String week,
    String today, {
    bool rebuild = false,
    HealthLimits limits = const HealthLimits(),
  }) => post('/v1/plans/weekly', {
    'week_start': week,
    'today': today,
    'limits': limits.toJson(),
    'rebuild': rebuild,
  });

  Future<List<RemoteRecord>> live(SyncTable table) async {
    final records = <RemoteRecord>[];
    var since = 0;
    while (true) {
      final page = await backend.store.pull(user, since: since, full: true);
      records.addAll(page.records.where((r) => r.table == table.name));
      since = page.nextSince;
      if (!page.more) return records;
    }
  }

  Future<List<String>> days() async =>
      [for (final s in await live(planSessionsTable)) s.data['day']! as String]
        ..sort();

  test('builds the rest of this week once, and syncs it', () async {
    await setUpPerson();
    final answers = await Future.wait([
      for (var i = 0; i < 4; i++) weekly('2026-12-28', '2026-12-30'),
    ]);
    expect(answers.map((r) => r.statusCode).toSet(), {200});
    final bodies = [for (final r in answers) jsonDecode(r.body) as Map];
    expect(bodies.where((b) => b['created'] == true), hasLength(1));
    expect(bodies.map((b) => b['plan_id']).toSet(), hasLength(1));

    expect(await live(plansTable), hasLength(1));
    final planned = await days();
    expect(planned, hasLength(3));
    expect(planned.first.compareTo('2026-12-30') >= 0, isTrue);
    final sessions = {for (final s in await live(planSessionsTable)) s.id};
    final items = await live(planItemsTable);
    expect(items.map((i) => i.data['plan_session_id']).toSet(), sessions);
    expect(
      items.every((i) => exerciseLibrary.containsKey(i.data['exercise_id'])),
      isTrue,
    );
  });

  test('plans for the day where the person is', () async {
    await setUpPerson();
    // Friday in Kiribati, which is 14 hours ahead, and so next week too.
    now = DateTime.utc(2026, 12, 31, 10, 30);
    expect((await weekly('2027-01-04', '2027-01-01')).statusCode, 200);
    // Sunday in American Samoa, 11 hours behind, while it is Monday here.
    now = DateTime.utc(2027, 1, 4, 10, 30);
    expect((await weekly('2026-12-28', '2027-01-03')).statusCode, 200);
  });

  test('refuses other weeks, bad input and unfinished setup', () async {
    Future<(int, String)> code(Future<http.Response> response) async {
      final r = await response;
      return (r.statusCode, (jsonDecode(r.body) as Map)['code'] as String);
    }

    expect(await code(weekly('2026-12-28', '2026-12-30')), (
      409,
      'setup_needed',
    ));
    await setUpPerson();
    for (final (week, today) in [
      ('2026-12-29', '2026-12-30'),
      ('2027-01-04', '2026-12-30'),
      ('2026-12-21', '2026-12-30'),
      ('2027-01-11', '2027-01-15'),
      ('soon', '2026-12-30'),
    ]) {
      expect(await code(weekly(week, today)), (400, 'invalid_request'));
    }
    expect(
      await code(
        post('/v1/plans/weekly', {
          'week_start': '2026-12-28',
          'today': '2026-12-30',
        }),
      ),
      (400, 'invalid_request'),
    );
    now = DateTime.utc(2027, 1, 1, 15);
    expect((await weekly('2027-01-04', '2027-01-01')).statusCode, 200);
    expect(await days(), hasLength(4));
  });

  test('new weeks need a trial or subscription, old ones stay', () async {
    await setUpPerson();
    expect((await weekly('2026-12-28', '2026-12-30')).statusCode, 200);
    now = now.add(const Duration(days: 35));
    final late = await weekly('2027-02-01', '2027-02-03');
    expect(late.statusCode, 402);
    expect(
      jsonDecode(late.body),
      containsPair('code', 'subscription_required'),
    );
    expect(await live(plansTable), hasLength(1));
  });

  test('planning again keeps finished workouts and the days gone', () async {
    now = DateTime.utc(2026, 12, 28, 15);
    await setUpPerson();
    await weekly('2026-12-28', '2026-12-28');
    final before = await live(planSessionsTable);
    before.sort(
      (a, b) => (a.data['day']! as String).compareTo(b.data['day']! as String),
    );
    final first = before.first;
    expect(first.data['day'], '2026-12-28');
    await push(workoutLogsTable, {
      'plan_session_id': first.id,
      'kind': first.data['kind'],
      'title': first.data['title'],
      'performed_on': '2026-12-28',
      'started_at': formatInstant(now),
      'ended_at': formatInstant(now),
      'rating': 'right',
    });

    now = now.add(const Duration(minutes: 1));
    await setUpPerson(styles: ['tai_chi'], days: 3);
    final again = await weekly('2026-12-28', '2026-12-28', rebuild: true);
    expect(jsonDecode(again.body), containsPair('created', true));
    final after = await live(planSessionsTable);
    expect(after.where((s) => s.id == first.id), hasLength(1));
    final fresh = after.where((s) => s.id != first.id);
    expect(fresh.map((s) => s.data['kind']).toSet(), {'tai_chi'});
    expect(fresh, hasLength(2));
    expect(fresh.map((s) => s.data['day']), isNot(contains('2026-12-28')));
    final sessions = after.map((s) => s.id).toSet();
    expect(
      (await live(planItemsTable))
          .every((i) => sessions.contains(i.data['plan_session_id'])),
      isTrue,
    );
  });

  test('a gym program shapes the week and goes on after a workout', () async {
    now = DateTime.utc(2026, 12, 28, 15);
    await setUpPerson(styles: ['gym'], days: 3, program: 'push_pull_legs');
    await weekly('2026-12-28', '2026-12-28');
    Future<List<String>> titles() async {
      final sessions = await live(planSessionsTable);
      sessions.sort(
        (a, b) =>
            (a.data['day']! as String).compareTo(b.data['day']! as String),
      );
      return [for (final s in sessions) s.data['title']! as String];
    }

    expect(await titles(), ['Push', 'Pull', 'Legs']);
    final push_ = (await live(planSessionsTable))
        .firstWhere((s) => s.data['title'] == 'Push');
    await push(workoutLogsTable, {
      'plan_session_id': push_.id,
      'kind': 'strength',
      'title': 'Push',
      'performed_on': '2026-12-28',
      'started_at': formatInstant(now),
      'ended_at': formatInstant(now),
    });
    await weekly('2026-12-28', '2026-12-28', rebuild: true);
    expect(await titles(), ['Push', 'Pull', 'Legs']);
  });

  test('a swap is saved and carries into next week', () async {
    now = DateTime.utc(2027, 1, 1, 15);
    await setUpPerson();
    await weekly('2026-12-28', '2027-01-01');
    final item = (await live(planItemsTable)).firstWhere(
      (i) =>
          i.data['block'] == 'main' &&
          exerciseLibrary[i.data['exercise_id']]!.kind == TrainingKind.strength,
    );
    final current = exerciseLibrary[item.data['exercise_id']]!;
    final other = alternativesTo(
      current,
      const Suitability(level: 1, gear: {'full_gym'}),
    ).first;
    now = now.add(const Duration(minutes: 1));
    final result = await push(
      planItemsTable,
      {
        ...item.data,
        'exercise_id': other.id,
        'swapped_from': current.id,
        'reps': other.timed ? null : 10,
        'seconds': other.seconds,
      },
      id: item.id,
      baseRev: item.rev,
    );
    expect(result.rejected, isEmpty);
    await weekly('2027-01-04', '2027-01-01');
    final next = (await live(planItemsTable))
        .where((i) => i.data['swapped_from'] == current.id && i.id != item.id);
    expect(next, isNotEmpty);
    expect(next.first.data['exercise_id'], other.id);
  });

  test('devices cannot make or remove parts of a plan', () async {
    await setUpPerson();
    await weekly('2026-12-28', '2026-12-30');
    final item = (await live(planItemsTable)).first;
    final session = (await live(planSessionsTable)).first;
    for (final result in [
      await push(planItemsTable, item.data),
      await push(planItemsTable, const {}, id: item.id, deleted: true),
      await push(planSessionsTable, session.data, id: session.id),
    ]) {
      expect(result.rejected.single.code, 'read_only');
      expect(result.applied, isEmpty);
    }
    expect((await live(planItemsTable)).any((i) => i.id == item.id), isTrue);
  });

  test('good weeks move Tai Chi on by one section', () async {
    now = DateTime.utc(2027, 1, 1, 15);
    await setUpPerson(styles: ['tai_chi'], days: 3);
    await weekly('2026-12-28', '2027-01-01');
    for (final s in await live(planSessionsTable)) {
      await push(workoutLogsTable, {
        'plan_session_id': s.id,
        'kind': 'tai_chi',
        'title': s.data['title'],
        'performed_on': s.data['day'],
        'started_at': formatInstant(now),
        'ended_at': formatInstant(now),
        'rating': 'right',
      });
    }
    await weekly('2027-01-04', '2027-01-01');
    final titles = {
      for (final s in await live(planSessionsTable))
        if ((s.data['day']! as String).compareTo('2027-01-04') >= 0)
          s.data['title'],
    };
    expect(titles, {'Tai Chi: Repulse the monkey'});
  });

  test('health answers shape the plan and are not kept anywhere', () async {
    await setUpPerson();
    backend.logs.clear();
    await weekly(
      '2026-12-28',
      '2026-12-30',
      limits: const HealthLimits(areas: {'knees'}, pregnant: true),
    );
    for (final i in await live(planItemsTable)) {
      final e = exerciseLibrary[i.data['exercise_id']]!;
      expect(e.pregnancySafe && !e.strains.contains('knees'), isTrue);
    }
    expect(backend.logs.single, isNot(contains('knees')));
  });

  test('one person’s plan stays hidden from another', () async {
    await setUpPerson();
    await weekly('2026-12-28', '2026-12-30');
    final stranger = await backend.store.pull(newId(), since: 0);
    expect(stranger.records.map((r) => r.table).toSet(), {'entitlements'});
  });

  group('meals', () {
    Future<http.Response> meals(
      String week,
      String today, {
      bool rebuild = false,
      FoodLimits limits = const FoodLimits(),
      bool pregnant = false,
    }) => post('/v1/plans/meals', {
      'week_start': week,
      'today': today,
      'limits': limits.toJson(),
      'pregnant': pregnant,
      'rebuild': rebuild,
    });

    Future<void> weigh() => push(measurementsTable, {
      'kind': 'weight',
      'value': 87,
      'measured_on': '2026-12-28',
      'measured_at': formatInstant(now),
    });

    Future<String> eat(RemoteRecord meal) async {
      final recipe = recipeLibrary[meal.data['recipe_id']]!;
      final id = newId();
      final result = await push(foodLogsTable, {
        'eaten_on': meal.data['day'],
        'slot': meal.data['slot'],
        'food_ref': 'recipe:${recipe.id}',
        'name': recipe.name,
        'amount': 1,
        'unit': 'serving',
        'nutrients': recipe.perServing,
        'plan_meal_id': meal.id,
        'logged_at': formatInstant(now),
      }, id: id);
      expect(result.rejected, isEmpty);
      return id;
    }

    test('one week is built once, with the calories worked out', () async {
      await setUpPerson();
      final early = await meals('2026-12-28', '2026-12-30');
      expect(early.statusCode, 409, reason: 'no weight yet');
      await weigh();
      await weekly('2026-12-28', '2026-12-30');
      final answers = await Future.wait([
        for (var i = 0; i < 4; i++) meals('2026-12-28', '2026-12-30'),
      ]);
      expect(answers.map((r) => r.statusCode).toSet(), {200});
      expect(
        answers.where((r) => (jsonDecode(r.body) as Map)['created'] == true),
        hasLength(1),
      );
      final plan = (await live(mealPlansTable)).single;
      // 1812.5 at rest × 1.4 = 2537.5, and workouts on top.
      expect(plan.data['maintenance'], greaterThan(2540));
      expect(
        plan.data['average_calories'],
        (plan.data['maintenance']! as int) - 400,
      );
      final planned = await live(planMealsTable);
      expect(planned, hasLength(5 * 4), reason: 'Wednesday to Sunday');
      expect(planned.map((m) => m.data['day']).toSet(), hasLength(5));
      final trained = {
        for (final s in await live(planSessionsTable)) s.data['day'],
      };
      for (final day in planned.map((m) => m.data['day']).toSet()) {
        final kcal = planned
            .where((m) => m.data['day'] == day)
            .fold(
              0.0,
              (sum, m) =>
                  sum +
                  recipeLibrary[m.data['recipe_id']]!.calories *
                      (m.data['servings']! as num),
            );
        final target =
            plan.data[trained.contains(day)
                    ? 'training_calories'
                    : 'rest_calories']!
                as int;
        expect(kcal, closeTo(target, target * 0.05));
      }
    });

    test('allergies and pregnancy are used and then forgotten', () async {
      await setUpPerson();
      await weigh();
      backend.logs.clear();
      await meals(
        '2026-12-28',
        '2026-12-30',
        limits: const FoodLimits(allergies: {'peanuts'}, avoid: ['salmon']),
        pregnant: true,
      );
      for (final m in await live(planMealsTable)) {
        final r = recipeLibrary[m.data['recipe_id']]!;
        expect(r.allergens, isNot(contains('peanuts')));
        expect(r.name, isNot(contains('Salmon')));
      }
      final plan = (await live(mealPlansTable)).single;
      expect(plan.data['average_calories'], plan.data['maintenance']);
      final everything = [
        ...backend.logs,
        for (final r in (await backend.store.pull(user, since: 0)).records)
          '${r.data}',
      ].join();
      expect(everything, isNot(contains('peanuts')));
      expect(everything, isNot(contains('pregnan')));
    });

    test('planning again keeps what was eaten', () async {
      await setUpPerson();
      await weigh();
      await meals('2026-12-28', '2026-12-30');
      final before = await live(planMealsTable);
      final today = before.where((m) => m.data['day'] == '2026-12-30');
      await eat(today.first);
      final again = await meals('2026-12-28', '2026-12-30', rebuild: true);
      expect(again.statusCode, 200);
      final after = await live(planMealsTable);
      expect(after, hasLength(before.length));
      expect(
        after.where((m) => m.data['day'] == '2026-12-30').map((m) => m.id),
        unorderedEquals(today.map((m) => m.id)),
      );
      final later = before.where((m) => m.data['day'] != '2026-12-30');
      expect(
        after.map((m) => m.id).toSet().intersection({
          for (final m in later) m.id,
        }),
        isEmpty,
      );
    });

    test('a swap is saved, and nothing else in a plan can change', () async {
      await setUpPerson();
      await weigh();
      await meals('2026-12-28', '2026-12-30');
      final meal = (await live(planMealsTable))
          .firstWhere((m) => m.data['slot'] == 'dinner');
      const next = 'red-lentil-dal';
      now = now.add(const Duration(minutes: 1));
      final swap = {
        ...meal.data,
        'recipe_id': next,
        'servings': 1.25,
        'swapped_from': meal.data['recipe_id'],
      };
      final done = await push(
        planMealsTable,
        swap,
        id: meal.id,
        baseRev: meal.rev,
      );
      expect(done.rejected, isEmpty);
      expect(
        (await live(planMealsTable))
            .singleWhere((m) => m.id == meal.id)
            .data['recipe_id'],
        next,
      );
      final plan = (await live(mealPlansTable)).single;
      for (final result in [
        await push(planMealsTable, meal.data),
        await push(planMealsTable, const {}, id: meal.id, deleted: true),
        await push(mealPlansTable, plan.data, id: plan.id),
      ]) {
        expect(result.rejected.single.code, 'read_only');
      }
    });

    test('refuses bad input, strangers and the end of the trial', () async {
      await setUpPerson();
      await weigh();
      for (final body in [
        {'week_start': '2026-12-28', 'today': '2026-12-30'},
        {
          'week_start': '2026-12-28',
          'today': '2026-12-30',
          'limits': {
            'allergies': ['gluten'],
            'avoid': <String>[],
          },
          'pregnant': false,
        },
      ]) {
        expect((await post('/v1/plans/meals', body)).statusCode, 400);
      }
      final refused = await http.post(
        backend.url.resolve('/v1/plans/meals'),
        headers: {'authorization': 'Bearer nobody'},
        body: '{}',
      );
      expect(refused.statusCode, 401);
      await meals('2026-12-28', '2026-12-30');
      final stranger = await backend.store.pull(newId(), since: 0);
      expect(stranger.records.map((r) => r.table).toSet(), {'entitlements'});
      now = now.add(const Duration(days: 35));
      expect((await meals('2027-02-01', '2027-02-03')).statusCode, 402);
      expect(await live(planMealsTable), hasLength(20));
    });
  });
}
