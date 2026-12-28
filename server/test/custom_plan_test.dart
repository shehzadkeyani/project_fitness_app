import 'dart:convert';

import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/testing.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

void main() {
  late TestBackend backend;
  var now = DateTime.utc(2026, 12, 28, 10);
  late String user;

  setUpAll(() async {
    backend = await TestBackend.start(migrations: 'migrations', now: () => now);
  });
  tearDownAll(() => backend.stop());
  setUp(() {
    now = DateTime.utc(2026, 12, 28, 10);
    user = newId();
  });

  Future<http.Response> post(String path, Object body) => http.post(
    backend.url.resolve(path),
    headers: {'authorization': 'Bearer ${testToken(user)}'},
    body: jsonEncode(body),
  );

  /// The code it was refused with, or null when it was saved.
  Future<String?> save(
    SyncTable table,
    String id,
    Map<String, Object?> data, {
    DateTime? at,
    bool deleted = false,
  }) async {
    final response = await post('/v1/sync/push', {
      'changes': [
        Change(
          changeId: newId(),
          table: table.name,
          id: id,
          deleted: deleted,
          editedAt: at ?? now,
          baseRev: 0,
          data: data,
        ).toJson(),
      ],
    });
    expect(response.statusCode, 200, reason: response.body);
    return PushResult.fromJson(
      jsonDecode(response.body) as Map<String, Object?>,
    ).rejected.firstOrNull?.code;
  }

  Map<String, Object?> plan(String name) => {
    'name': name,
    'created_at': formatInstant(now),
  };
  Map<String, Object?> workout(String planId, List<String> days) => {
    'custom_plan_id': planId,
    'position': 0,
    'title': 'Swimming',
    'kind': 'cardio',
    'days': days,
    'minutes': 60,
    'effort': 'hard',
    'warm_up': 0,
  };

  Future<List<RemoteRecord>> live(SyncTable table) async => [
    for (final r in (await backend.store.pull(
      user,
      since: 0,
      full: true,
    )).records)
      if (r.table == table.name) r,
  ];

  test('keeps at most three plans, and removing one makes room', () async {
    final ids = [for (var i = 0; i < 4; i++) newId()];
    for (final id in ids.take(3)) {
      expect(await save(customPlansTable, id, plan('Mine')), isNull);
    }
    expect(
      await save(customPlansTable, ids[3], plan('Fourth')),
      'plan_limit_reached',
    );
    now = now.add(const Duration(minutes: 1));
    expect(await save(customPlansTable, ids[0], plan('Renamed')), isNull);
    expect(
      await save(customPlansTable, ids[1], const {}, deleted: true),
      isNull,
    );
    expect(await save(customPlansTable, ids[3], plan('Fourth')), isNull);
    now = now.add(const Duration(minutes: 1));
    expect(
      await save(customPlansTable, ids[1], plan('Back again')),
      'plan_limit_reached',
    );
    expect(await live(customPlansTable), hasLength(3));
  });

  test(
    'after the trial plans can be left, read and removed, not made',
    () async {
      final id = newId(), workoutId = newId();
      expect(await save(customPlansTable, id, plan('Mine')), isNull);
      final offline = now.add(const Duration(days: 29));
      now = now.add(const Duration(days: 40));
      expect(
        await save(customPlansTable, newId(), plan('Late')),
        'subscription_required',
      );
      expect(
        await save(customWorkoutsTable, newId(), workout(id, ['mon'])),
        'subscription_required',
      );
      // Made during the trial on a device that was offline since.
      expect(
        await save(
          customWorkoutsTable,
          workoutId,
          workout(id, ['mon']),
          at: offline,
        ),
        isNull,
      );
      expect(await live(customPlansTable), hasLength(1));
      // Which plan is followed is not paid for.
      expect(
        await save(planChoicesTable, newId(), {
          'custom_plan_id': null,
          'started_on': '2027-02-06',
          'chosen_at': formatInstant(now),
        }),
        isNull,
      );
      expect(await save(customPlansTable, id, const {}, deleted: true), isNull);
      expect(await live(customPlansTable), isEmpty);
    },
  );

  test('a prediction comes back as it was sent', () async {
    final data = {
      'custom_plan_id': null,
      'plan_name': 'Suggested plan',
      'starts_on': '2026-12-28',
      'days': 14,
      'made_at': formatInstant(now),
      'engine_version': 1,
      'female': 0,
      'age': 36,
      'height_cm': 178.0,
      'weight_kg': 87.0,
      'fat_percent': null,
      'activity': 1.4,
      'intake_change': -400.0,
      'activity_change': 1.25,
      'muscle_per_day': 0.01,
      'carb_share': 0.5,
      'correction': 0.0,
      'low': [87.0, 86.1, 85.4],
      'middle': [87.0, 86.5, 86.0],
      'high': [87.0, 86.9, 86.7],
    };
    expect(await save(predictionsTable, newId(), data), isNull);
    final saved = (await live(predictionsTable)).single.data;
    for (final MapEntry(:key, :value) in data.entries) {
      expect(saved[key], value, reason: key);
    }
    expect(
      await save(predictionsTable, newId(), {
        ...data,
        'low': ['a lot'],
      }),
      isNotNull,
    );
  });

  test('suggested meals follow the training days of an own plan', () async {
    await save(profilesTable, user, {
      'name': 'Sam',
      'birth_year': 1990,
      'birth_month': 4,
      'sex': 'male',
      'height_cm': 178,
      'units': 'us',
      'styles': ['gym'],
      'plan_days': 3,
      'session_minutes': 45,
      'level': 'beginner',
      'equipment': ['full_gym'],
    });
    await save(goalsTable, newId(), {
      'type': 'lose_fat',
      'activated_at': formatInstant(now),
    });
    await save(measurementsTable, newId(), {
      'kind': 'weight',
      'value': 87,
      'measured_on': '2026-12-28',
      'measured_at': formatInstant(now),
    });
    Future<Map<String, Object?>> meals() async {
      final response = await post('/v1/plans/meals', {
        'week_start': '2026-12-28',
        'today': '2026-12-28',
        'limits': const FoodLimits().toJson(),
        'pregnant': false,
        'rebuild': true,
      });
      expect(response.statusCode, 200, reason: response.body);
      return (await live(mealPlansTable)).single.data;
    }

    final before = await meals();
    final id = newId();
    await save(customPlansTable, id, plan('Swimmer'));
    await save(customWorkoutsTable, newId(), workout(id, ['tue', 'thu']));
    now = now.add(const Duration(minutes: 1));
    expect((await meals())['maintenance'], before['maintenance']);
    await save(planChoicesTable, newId(), {
      'custom_plan_id': id,
      'started_on': '2026-12-28',
      'chosen_at': formatInstant(now),
    });
    now = now.add(const Duration(minutes: 1));
    final after = await meals();
    // Two hours of hard swimming, less what rest burns anyway, over a week.
    expect(
      (after['maintenance']! as int) - (before['maintenance']! as int),
      closeTo(2 * (7.5 - 1) * 87 / 7, 10),
    );
  });

  test('one person’s plans stay hidden from another', () async {
    await save(customPlansTable, newId(), plan('Mine'));
    user = newId();
    expect(await live(customPlansTable), isEmpty);
  });
}
