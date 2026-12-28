import 'dart:convert';

import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/fitness_server.dart';
import 'package:fitness_server/testing.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:postgres/postgres.dart' show Sql;
import 'package:test/test.dart';

/// Answers like RevenueCat's version 2 API.
class FakeStore {
  final subscriptions = <String, List<Map<String, Object?>>>{};
  final calls = <String>[];
  bool down = false;

  late final client = MockClient((request) async {
    calls.add('${request.method} ${request.url.path}');
    if (down) return http.Response('{}', 503);
    expect(request.headers['authorization'], 'Bearer sk_test');
    final parts = request.url.pathSegments;
    expect(parts.take(3), ['v2', 'projects', 'proj1']);
    if (request.method == 'GET' && parts.last == 'subscriptions') {
      final found = subscriptions[parts[4]];
      return found == null
          ? http.Response('{"type":"resource_missing"}', 404)
          : http.Response(jsonEncode({'items': found}), 200);
    }
    return http.Response('{}', 200);
  });
}

void main() {
  late TestBackend backend;
  late FakeStore shop;
  late List<http.Request> signInCalls;
  var signInDown = false;
  var now = DateTime.utc(2027, 1, 1, 10);
  late String user;

  setUpAll(() async {
    shop = FakeStore();
    signInCalls = [];
    backend = await TestBackend.start(
      migrations: 'migrations',
      now: () => now,
      billing: (_) => RevenueCat(
        project: 'proj1',
        secretKey: 'sk_test',
        purchaseLink: 'https://pay.rev.cat/token',
        client: shop.client,
      ),
      signIn: SignInAdmin(
        authUrl: 'http://auth.test',
        key: 'admin',
        client: MockClient((request) async {
          signInCalls.add(request);
          return http.Response('{}', signInDown ? 500 : 200);
        }),
      ),
    );
  });
  tearDownAll(() => backend.stop());
  setUp(() {
    now = DateTime.utc(2027, 1, 1, 10);
    user = newId();
    shop
      ..down = false
      ..calls.clear();
    signInCalls.clear();
    signInDown = false;
  });

  Future<http.Response> call(
    String method,
    String path, {
    Object? body,
    String? authorization,
  }) async {
    final request = http.Request(method, backend.url.resolve(path))
      ..headers['authorization'] =
          authorization ??
          'Bearer ${testToken(user, email: 'sam+x@example.com')}';
    if (body != null) request.body = jsonEncode(body);
    return http.Response.fromStream(await request.send());
  }

  Future<Map<String, Object?>> entitlement() async =>
      jsonDecode((await call('GET', '/v1/me/entitlement')).body)
          as Map<String, Object?>;

  Future<http.Response> news(Object? event, {String? secret}) => call(
    'POST',
    '/v1/webhooks/revenuecat',
    body: {'event': event},
    authorization: secret ?? testWebhookSecret,
  );

  Map<String, Object?> sold({
    String store = 'app_store',
    int days = 31,
    bool open = true,
    String status = 'active',
    String renewal = 'will_renew',
    String environment = 'production',
    String id = 'sub1',
  }) {
    final end = now.add(Duration(days: days)).millisecondsSinceEpoch;
    return {
      'id': id,
      'store': store,
      'status': status,
      'gives_access': open,
      'auto_renewal_status': renewal,
      'environment': environment,
      'current_period_starts_at': now.millisecondsSinceEpoch,
      'current_period_ends_at': end,
      'ends_at': end,
      'management_url': 'https://manage.test/$store',
    };
  }

  test('a purchase opens the account, and its end closes it', () async {
    await entitlement();
    shop.subscriptions[user] = [sold()];
    expect((await news({'app_user_id': user})).statusCode, 200);
    expect(await entitlement(), {
      'trial_ends_at': '2027-01-31T10:00:00.000Z',
      'status': 'active',
      'renews_at': '2027-02-01T10:00:00.000Z',
      'source': 'apple',
      'will_renew': 1,
      'period': 'month',
    });

    // Cancelled: open until the end of what was paid.
    now = DateTime.utc(2027, 1, 20);
    shop.subscriptions[user]![0]['auto_renewal_status'] = 'will_not_renew';
    await news({'app_user_id': user});
    expect(
      await entitlement(),
      allOf(containsPair('status', 'active'), containsPair('will_renew', 0)),
    );

    now = DateTime.utc(2027, 2, 1, 11);
    shop.subscriptions[user]![0]
      ..['gives_access'] = false
      ..['status'] = 'expired';
    await news({'app_user_id': user});
    final ended = await entitlement();
    expect(ended['status'], 'none');
    expect(ended['renews_at'], '2027-02-01T10:00:00.000Z');
    expect(hasPaidAccess(ended, now), isFalse);
    // What was made before the end still counts when it arrives late.
    expect(wasPaidFor(ended, DateTime.utc(2027, 2, 1, 9)), isTrue);
    expect(wasPaidFor(ended, now), isFalse);
  });

  test('a card subscription opens another device through the sync', () async {
    final before = await backend.store.pull(user, since: 0);
    shop.subscriptions[user] = [sold(store: 'rc_billing', days: 365)];
    expect((await call('POST', '/v1/me/entitlement/refresh')).statusCode, 200);
    final news = await backend.store.pull(user, since: before.nextSince);
    expect(news.records.single.table, 'entitlements');
    expect(news.records.single.data['source'], 'stripe');
    expect(news.records.single.data['period'], 'year');
    // Asking again changes nothing, so devices have nothing new to read.
    await call('POST', '/v1/me/entitlement/refresh');
    final again = await backend.store.pull(user, since: news.nextSince);
    expect(again.records, isEmpty);
  });

  test('a refund during the free month gives the free month back', () async {
    await entitlement();
    shop.subscriptions[user] = [sold(open: false, status: 'expired')];
    await call('POST', '/v1/me/entitlement/refresh');
    expect((await entitlement())['status'], 'trial');
    now = DateTime.utc(2027, 2, 2);
    shop.subscriptions[user] = [sold(open: false, status: 'expired')];
    await call('POST', '/v1/me/entitlement/refresh');
    final after = await entitlement();
    expect(after['status'], 'none');
    expect(after['renews_at'], formatInstant(now), reason: 'not in the future');
  });

  test('a failed payment keeps the account open while the store retries', () {
    final late = entitlementAfter(
      {'trial_ends_at': '2026-12-01T00:00:00.000Z', 'status': 'active'},
      Subscription(open: true, late: true, endsAt: now),
      now,
    );
    expect(late['status'], 'grace');
    expect(hasPaidAccess(late, now.add(const Duration(days: 20))), isTrue);
    expect(hasPaidAccess(late, now.add(const Duration(days: 31))), isFalse);
  });

  test('access does not outlast missing news for long', () {
    final paid = {
      'trial_ends_at': '2026-12-01T00:00:00.000Z',
      'status': 'active',
      'renews_at': formatInstant(now),
    };
    expect(hasPaidAccess(paid, now.add(const Duration(days: 6))), isTrue);
    expect(hasPaidAccess(paid, now.add(const Duration(days: 8))), isFalse);
  });

  test('practice cards do not count, Apple reviewers do', () async {
    await entitlement();
    shop.subscriptions[user] = [
      sold(store: 'rc_billing', environment: 'sandbox'),
    ];
    await call('POST', '/v1/me/entitlement/refresh');
    expect((await entitlement())['status'], 'trial');
    shop.subscriptions[user] = [sold(environment: 'sandbox')];
    await call('POST', '/v1/me/entitlement/refresh');
    expect((await entitlement())['status'], 'active');
  });

  test('of two subscriptions, the open one counts', () async {
    await entitlement();
    shop.subscriptions[user] = [
      sold(open: false, status: 'expired', days: 90, id: 'old'),
      sold(store: 'play_store'),
    ];
    await call('POST', '/v1/me/entitlement/refresh');
    expect(
      await entitlement(),
      allOf(containsPair('status', 'active'), containsPair('source', 'google')),
    );
  });

  test('a subscription that moves changes both accounts', () async {
    final first = user;
    await entitlement();
    shop.subscriptions[first] = [sold()];
    await news({'app_user_id': first});
    user = newId();
    await entitlement();
    shop.subscriptions[user] = shop.subscriptions.remove(first)!;
    await news({
      'type': 'TRANSFER',
      'transferred_from': [first],
      'transferred_to': [user],
    });
    expect((await entitlement())['status'], 'active');
    user = first;
    expect((await entitlement())['status'], 'trial');
  });

  test(
    'news is refused without the secret and ignored for strangers',
    () async {
      expect((await news({'app_user_id': user}, secret: 'no')).statusCode, 401);
      expect((await news({'app_user_id': user}, secret: '')).statusCode, 401);
      expect(shop.calls, isEmpty);
      expect((await news({'app_user_id': user})).statusCode, 200);
      expect(
        (await news({'app_user_id': r'$RCAnonymousID:1'})).statusCode,
        200,
      );
      expect((await news(null)).statusCode, 200);
      expect(shop.calls, isEmpty);
      expect(await backend.store.knows(user), isFalse);
    },
  );

  test('when the store is down the news is asked for again', () async {
    await entitlement();
    shop.subscriptions[user] = [sold()];
    shop.down = true;
    expect((await news({'app_user_id': user})).statusCode, 503);
    expect((await entitlement())['status'], 'trial');
    shop.down = false;
    now = now.add(const Duration(days: 40));
    expect(await backend.store.overdueSubscriptions(), isNot(contains(user)));
    await news({'app_user_id': user});
    now = now.add(const Duration(days: 40));
    expect(await backend.store.overdueSubscriptions(), contains(user));
  });

  test('checkout opens the payment page, once', () async {
    final answer = await call(
      'POST',
      '/v1/billing/checkout',
      body: {'period': 'year'},
    );
    expect(answer.statusCode, 200);
    final url = Uri.parse((jsonDecode(answer.body) as Map)['url'] as String);
    expect(url.host, 'pay.rev.cat');
    expect(url.path, '/token/$user');
    expect(url.queryParameters, {
      'email': 'sam+x@example.com',
      'package_id': r'$rc_annual',
    });
    expect(
      (await call('POST', '/v1/billing/checkout', body: {})).statusCode,
      400,
    );
    // Bought on the phone a moment ago, and this computer does not know yet.
    shop.subscriptions[user] = [sold()];
    final twice = await call(
      'POST',
      '/v1/billing/checkout',
      body: {'period': 'month'},
    );
    expect(twice.statusCode, 409);
    expect(twice.body, contains('already_subscribed'));
    final manage = await call('GET', '/v1/billing/manage');
    expect(manage.body, contains('https://manage.test/app_store'));
  });

  group('deleting an account', () {
    Future<int> rows(String table) async =>
        (await backend.pool.execute(
              Sql.named(
                'select count(*) from app.$table where user_id = @user::uuid',
              ),
              parameters: {'user': user},
            )).single[0]!
            as int;

    Future<void> fill() => backend.store.push(user, [
      Change(
        changeId: newId(),
        table: 'measurements',
        id: newId(),
        deleted: false,
        editedAt: now,
        baseRev: 0,
        data: {
          'kind': 'weight',
          'value': 80.0,
          'measured_on': '2027-01-01',
          'measured_at': '2027-01-01T09:00:00.000Z',
        },
      ),
    ]);

    test('leaves nothing, cancels card payments and stays deleted', () async {
      final stranger = newId();
      await backend.store.pull(stranger, since: 0);
      await fill();
      shop.subscriptions[user] = [
        sold(store: 'rc_billing', id: 'card'),
        sold(id: 'phone'),
      ];
      expect((await call('DELETE', '/v1/me')).statusCode, 200);
      final tables = await backend.pool.execute(
        "select table_name::text from information_schema.columns where table_schema = 'app' "
        "and column_name = 'user_id' and table_name <> 'deleted_accounts'",
      );
      expect(tables.length, greaterThan(20));
      for (final t in tables) {
        expect(await rows(t[0]! as String), 0, reason: '${t[0]}');
      }
      expect(shop.calls, [
        'GET /v2/projects/proj1/customers/$user/subscriptions',
        'POST /v2/projects/proj1/subscriptions/card/actions/cancel',
        'DELETE /v2/projects/proj1/customers/$user',
      ]);
      expect(signInCalls.single.url.path, '/admin/users/$user');
      expect(await backend.store.unfinishedDeletions(), isNot(contains(user)));

      // Another device still has a valid sign-in.
      for (final (method, path, body) in [
        ('GET', '/v1/sync/pull?since=0', null),
        ('POST', '/v1/sync/push', {'changes': <Object>[]}),
        ('GET', '/v1/me/entitlement', null),
      ]) {
        final answer = await call(method, path, body: body);
        expect(answer.statusCode, 401, reason: path);
      }
      expect(await backend.store.knows(user), isFalse);
      expect(await backend.store.knows(stranger), isTrue);
      expect(backend.logs, contains('account deleted $user'));
    });

    test('finishes later when an outside service is down', () async {
      await fill();
      shop.down = true;
      signInDown = true;
      expect((await call('DELETE', '/v1/me')).statusCode, 200);
      expect(await rows('measurements'), 0);
      expect(await backend.store.unfinishedDeletions(), contains(user));
      shop.down = false;
      signInDown = false;
      final removal = AccountRemoval(
        backend.store,
        billing: RevenueCat(
          project: 'proj1',
          secretKey: 'sk_test',
          client: shop.client,
        ),
        signIn: SignInAdmin(
          authUrl: 'http://auth.test',
          key: 'admin',
          client: MockClient((_) async => http.Response('{}', 404)),
        ),
      );
      expect(await removal.finish(), 0);
      expect(await backend.store.unfinishedDeletions(), isEmpty);
    });
  });

  test(
    'without a shop nothing is sold, and the free month still runs',
    () async {
      final closed = await TestBackend.start(migrations: 'migrations');
      addTearDown(closed.stop);
      Future<http.Response> post(String path, [Object? body]) => http.post(
        closed.url.resolve(path),
        headers: {'authorization': 'Bearer ${testToken(user)}'},
        body: jsonEncode(body ?? {}),
      );
      final answer = await post('/v1/billing/checkout', {'period': 'month'});
      expect(answer.statusCode, 409);
      expect(answer.body, contains('billing_closed'));
      expect(
        (await post('/v1/me/entitlement/refresh')).body,
        contains('trial'),
      );
      expect((await post('/v1/webhooks/revenuecat')).statusCode, 401);
    },
  );

  test('the practice shop goes through every state', () async {
    late PracticeBilling practice;
    final local = await TestBackend.start(
      migrations: 'migrations',
      billing: (_) => practice = PracticeBilling(
        address: Uri.parse('http://localhost:8080'),
      ),
    );
    addTearDown(local.stop);
    final headers = {'authorization': 'Bearer ${testToken(user)}'};
    final answer = await http.post(
      local.url.resolve('/v1/billing/checkout'),
      headers: headers,
      body: '{"period":"month"}',
    );
    final url = Uri.parse((jsonDecode(answer.body) as Map)['url'] as String);
    final page = local.url.resolve(url.path);
    Future<String> press(String action) async {
      final done = await http.Client().send(
        http.Request('POST', page.resolve('${page.path}/$action'))
          ..followRedirects = false,
      );
      expect(done.statusCode, 303);
      return (await local.store.entitlement(user))['status']! as String;
    }

    expect((await http.get(page)).body, contains('Free month, until'));
    expect(await press('year'), 'active');
    expect((await http.get(page)).body, contains('paid every year'));
    expect(await press('cancel'), 'active');
    expect((await http.get(page)).body, contains('Cancelled'));
    expect(await press('end'), 'none');
    expect(
      hasPaidAccess(await local.store.entitlement(user), DateTime.now()),
      isFalse,
    );
    expect(await press('restart'), 'trial');
    expect(await practice.find(user), isNull);
    expect((await http.get(page.resolve('/practice/guess'))).statusCode, 404);
    expect(local.logs.join(), isNot(contains(page.pathSegments.last)));
  });

  test('policies and help open without signing in', () async {
    for (final page in [
      'privacy',
      'health-privacy',
      'terms',
      'support',
      'delete-account',
      'paid',
    ]) {
      final answer = await http.get(backend.url.resolve('/$page'));
      expect(answer.statusCode, 200, reason: page);
      expect(answer.body, contains('Draft.'));
      expect(answer.body, isNot(contains('{{')));
      if (page != 'support' && page != 'paid') {
        expect(answer.body, contains('[company name]'));
      }
    }
  });
}
