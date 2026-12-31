import 'dart:convert';

import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/fitness_server.dart';
import 'package:fitness_server/testing.dart';
import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';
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

  Future<http.Response> call(
    String method,
    String path, {
    String? token,
    Object? body,
    Map<String, String>? headers,
  }) async {
    final request = http.Request(method, backend.url.resolve(path));
    request.headers.addAll({
      'authorization': 'Bearer ${token ?? testToken(user)}',
      ...?headers,
    });
    if (body != null) request.body = body is String ? body : jsonEncode(body);
    return http.Response.fromStream(await request.send());
  }

  Change weight(
    double kg, {
    String? id,
    String? changeId,
    DateTime? at,
    bool deleted = false,
    int baseRev = 0,
  }) => Change(
    changeId: changeId ?? newId(),
    table: 'measurements',
    id: id ?? newId(),
    deleted: deleted,
    editedAt: at ?? now,
    baseRev: baseRev,
    data: {
      'kind': 'weight',
      'value': kg,
      'measured_on': '2026-12-28',
      'measured_at': '2026-12-28T09:00:00.000Z',
    },
  );

  Future<PushResult> push(List<Change> changes, {String? as}) async {
    final response = await call(
      'POST',
      '/v1/sync/push',
      token: testToken(as ?? user),
      body: {
        'changes': [for (final c in changes) c.toJson()],
      },
    );
    expect(response.statusCode, 200, reason: response.body);
    return PushResult.fromJson(
      jsonDecode(response.body) as Map<String, Object?>,
    );
  }

  Future<PullResult> pull({
    int since = 0,
    bool full = false,
    String? as,
  }) async {
    final response = await call(
      'GET',
      '/v1/sync/pull?since=$since${full ? '&full=1' : ''}',
      token: testToken(as ?? user),
    );
    expect(response.statusCode, 200, reason: response.body);
    return PullResult.fromJson(
      jsonDecode(response.body) as Map<String, Object?>,
    );
  }

  Future<List<double>> weights({String? as}) async => [
    for (final r in (await pull(as: as)).records)
      if (r.table == 'measurements') r.data['value']! as double,
  ];

  test('someone who is 18 where they are can join', () async {
    // The month after their birthday month has begun in New Zealand only.
    now = DateTime.utc(2026, 12, 31, 15);
    Change person(int month) => Change(
      changeId: newId(),
      table: 'profiles',
      id: user,
      deleted: false,
      editedAt: now,
      baseRev: 0,
      data: {
        'name': 'Sam',
        'birth_year': 2008,
        'birth_month': month,
        'sex': 'male',
        'height_cm': 178,
        'units': 'metric',
        'country': 'NZ',
        'time_zone': 'Pacific/Auckland',
      },
    );
    expect((await push([person(12)])).rejected, isEmpty);
    now = DateTime.utc(2026, 12, 31, 9);
    expect((await push([person(12)])).rejected, hasLength(1));
  });

  test('every endpoint refuses missing, expired, forged and non-user tokens', () async {
    for (final (method, path) in [
      ('POST', '/v1/sync/push'),
      ('GET', '/v1/sync/pull'),
      ('GET', '/v1/me/entitlement'),
    ]) {
      for (final token in [
        '',
        'junk',
        testToken(user, validFor: const Duration(seconds: -5)),
        testToken(user, role: 'service_role'),
        testToken('not-a-uuid'),
        '${testToken(user).substring(0, 60)}x${testToken(user).substring(61)}',
      ]) {
        final response = await call(
          method,
          path,
          token: token,
          body: method == 'POST' ? {'changes': []} : null,
        );
        expect(response.statusCode, 401, reason: '$method $path');
        expect(jsonDecode(response.body), containsPair('code', 'signed_out'));
      }
    }
  });

  test('a stranger never sees or changes someone else’s records', () async {
    final stranger = newId();
    final mine = weight(80);
    await push([mine]);
    expect(await weights(as: stranger), isEmpty);
    // Even using the same record id, the stranger only touches their own copy.
    await push([
      weight(99, id: mine.id, at: now.add(const Duration(minutes: 1))),
    ], as: stranger);
    await push([weight(1, id: mine.id, deleted: true)], as: stranger);
    expect(await weights(), [80]);
    final entitlement = await call(
      'GET',
      '/v1/me/entitlement',
      token: testToken(stranger),
    );
    expect(entitlement.statusCode, 200);
  });

  test('the database itself hides other people’s rows', () async {
    await push([weight(80)]);
    Future<int> visible(String? as) => backend.pool.runTx((tx) async {
      await tx.execute('set local role fitness_api');
      if (as != null) {
        await tx.execute(
          Sql.named("select set_config('app.user_id', @u, true)"),
          parameters: {'u': as},
        );
      }
      var count = 0;
      for (final t in ['user_state', 'applied_changes', ...syncTables.keys]) {
        count += (await tx.execute('select 1 from app.$t')).length;
      }
      return count;
    });
    expect(await visible(null), 0);
    expect(await visible(newId()), 0);
    expect(await visible(user), 4);
  });

  test(
    'the trial starts once, for 30 days, and apps cannot change it',
    () async {
      final first = jsonDecode((await call('GET', '/v1/me/entitlement')).body);
      expect(first, containsPair('trial_ends_at', '2027-01-27T10:00:00.000Z'));
      now = now.add(const Duration(days: 5));
      expect(jsonDecode((await call('GET', '/v1/me/entitlement')).body), first);
      final result = await push([
        Change(
          changeId: newId(),
          table: 'entitlements',
          id: user,
          deleted: false,
          editedAt: now,
          baseRev: 1,
          data: const {'status': 'active'},
        ),
      ]);
      expect(result.rejected.single.code, 'read_only');
    },
  );

  test('sending an edit again changes nothing, even after someone else’s newer edit', () async {
    final id = newId();
    // This device's clock is an hour ahead, so the server uses its own time.
    final first = weight(80, id: id, at: now.add(const Duration(hours: 1)));
    final rev = (await push([first])).rev;
    expect((await push([first])).rev, rev);
    now = now.add(const Duration(minutes: 3));
    await push([weight(81, id: id)]);
    now = now.add(const Duration(minutes: 3));
    final again = await push([first]);
    expect(again.applied, [first.changeId]);
    expect(await weights(), [81]);
  });

  test(
    'the later edit wins and a delete beats any edit, in either order',
    () async {
      final a = newId(), b = newId();
      final early = now.subtract(const Duration(minutes: 9)),
          late = now.subtract(const Duration(minutes: 1));
      await push([weight(70, id: a, at: early), weight(71, id: a, at: late)]);
      await push([weight(71, id: b, at: late), weight(70, id: b, at: early)]);
      expect(await weights(), [71, 71]);
      await push([
        weight(0, id: a, at: early, deleted: true),
        weight(72, id: a),
      ]);
      expect(await weights(), [71]);
    },
  );

  test('one bad edit does not block the good ones', () async {
    final bad = weight(9000), good = weight(80);
    final result = await push([
      bad,
      good,
      Change(
        changeId: newId(),
        table: 'user_state',
        id: newId(),
        deleted: false,
        editedAt: now,
        baseRev: 0,
        data: const {},
      ),
    ]);
    expect(result.applied, [good.changeId]);
    expect(result.rejected.map((r) => r.code), [
      'invalid_record',
      'unknown_table',
    ]);
    expect(await weights(), [80]);
  });

  test('a date the database refuses is reported, not lost', () async {
    final c = weight(80);
    c.data['measured_on'] = '2026-02-30';
    expect((await push([c])).rejected.single.code, 'invalid_record');
  });

  test('pull pages through everything in order', () async {
    for (var i = 0; i < 3; i++) {
      await push([for (var j = 0; j < 200; j++) weight(50 + i * 100 + j / 10)]);
    }
    final first = await pull();
    expect((first.records.length, first.more), (maxPullRecords, true));
    final second = await pull(since: first.nextSince, full: true);
    expect((second.records.length, second.more), (101, false));
    final revs = [
      ...first.records,
      ...second.records,
    ].map((r) => r.rev).toList();
    expect(revs, [for (var i = 1; i <= 601; i++) i]);
    expect((await pull(since: second.nextSince)).records, isEmpty);
  });

  test(
    'two devices sending together never hide a change from a third',
    () async {
      await push([]);
      var since = 0, seen = <String>{}, done = false;
      final sent = [for (var i = 0; i < 40; i++) weight(60 + i / 10)];
      final reader = () async {
        while (true) {
          final last = done;
          final page = await pull(since: since);
          seen.addAll(page.records.map((r) => r.id));
          since = page.nextSince;
          if (last) return;
        }
      }();
      await Future.wait([
        for (final c in sent) push([c]),
      ]);
      done = true;
      await reader;
      expect(seen, containsAll(sent.map((c) => c.id)));
    },
  );

  test(
    'old deletions are forgotten and long-absent devices start again',
    () async {
      final id = newId();
      final rev = (await push([weight(80, id: id)])).rev;
      await push([weight(0, id: id, deleted: true), weight(81)]);
      now = now.add(const Duration(days: 89));
      await backend.store.purge();
      expect((await pull(since: rev)).reset, isFalse);
      now = now.add(const Duration(days: 2));
      await backend.store.purge();
      expect((await pull(since: rev)).reset, isTrue);
      expect((await pull(since: rev, full: true)).reset, isFalse);
      // The absent device still has an unsent edit of the deleted record.
      await push([weight(82, id: id, baseRev: rev)]);
      expect(await weights(), [81]);
    },
  );

  test('bad requests get a clear 400', () async {
    for (final body in [
      'nope',
      '[]',
      '{"changes": 1}',
      '{"changes": [{"id": "x"}]}',
      '{"changes": [1]}',
    ]) {
      final response = await call('POST', '/v1/sync/push', body: body);
      expect(response.statusCode, 400, reason: body);
      expect(
        jsonDecode(response.body),
        containsPair('code', 'invalid_request'),
      );
    }
    expect(
      (await call('POST', '/v1/sync/push', body: 'x' * 1100000)).statusCode,
      413,
    );
    expect((await call('GET', '/v1/sync/pull?since=-1')).statusCode, 400);
    expect((await call('GET', '/v1/nothing')).statusCode, 404);
  });

  test('logs hold no personal data', () async {
    backend.logs.clear();
    await push([weight(83.7), weight(9000)]);
    await call('GET', '/v1/sync/pull?since=0');
    await call('POST', '/v1/sync/push', body: '{"secret": 83.7}');
    expect(backend.logs, hasLength(3));
    for (final line in backend.logs) {
      expect(
        line,
        matches(
          RegExp(r'^(GET|POST) /v1/sync/(push|pull) \d{3} \d+ms [a-z_-]+$'),
        ),
      );
    }
  });

  test('the rate limiter slows one person and frees them next minute', () {
    var time = DateTime.utc(2026, 1, 1, 0, 0, 50);
    final limiter = RateLimiter(limit: 2, now: () => time);
    expect(
      [limiter.check('a'), limiter.check('a'), limiter.check('a')],
      [null, null, 10],
    );
    expect(limiter.check('b'), isNull);
    time = time.add(const Duration(seconds: 10));
    expect(limiter.check('a'), isNull);
  });
}
