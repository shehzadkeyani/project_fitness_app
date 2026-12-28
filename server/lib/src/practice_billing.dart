import 'dart:convert';
import 'dart:math';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'billing.dart';
import 'sync_store.dart';

/// Stands in for the stores on one's own computer. Nothing is paid, and what
/// was "bought" is forgotten when the server stops.
class PracticeBilling implements Billing {
  PracticeBilling({required this.address, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final Uri address;
  final DateTime Function() _now;
  final _bought = <String, Subscription>{};

  /// Whoever holds the token can change that person's practice subscription.
  final _people = <String, String>{};

  @override
  Future<Subscription?> find(String userId) async => _bought[userId];

  @override
  Uri checkout(String userId, {String? email, required BillingPeriod period}) =>
      _page(userId);

  Uri _page(String userId) {
    var token = _people.entries
        .where((e) => e.value == userId)
        .firstOrNull
        ?.key;
    if (token == null) {
      final random = Random.secure();
      token = base64Url.encode([
        for (var i = 0; i < 24; i++) random.nextInt(256),
      ]);
      _people[token] = userId;
    }
    return address.resolve('/practice/$token');
  }

  @override
  Future<void> forget(String userId) async => _bought.remove(userId);

  void addRoutes(Router router, SyncStore store) {
    Response page(String token, Map<String, Object?> now) => Response.ok(
      _html(token, now, _now().toUtc()),
      headers: {
        'content-type': 'text/html; charset=utf-8',
        'cache-control': 'no-store',
        'referrer-policy': 'no-referrer',
      },
    );
    router
      ..get('/practice/<token>', (Request _, String token) async {
        final user = _people[token];
        if (user == null) return Response.notFound('This page has expired.');
        return page(token, await store.entitlement(user));
      })
      ..post('/practice/<token>/<action>', (
        Request _,
        String token,
        String action,
      ) async {
        final user = _people[token];
        if (user == null) return Response.notFound('This page has expired.');
        final now = _now().toUtc(), old = _bought[user];
        Subscription buy(BillingPeriod period, int days) => Subscription(
          open: true,
          endsAt: now.add(Duration(days: days)),
          willRenew: true,
          source: 'stripe',
          period: period,
          manageUrl: _page(user),
        );
        switch (action) {
          case 'month':
            _bought[user] = buy(BillingPeriod.month, 30);
          case 'year':
            _bought[user] = buy(BillingPeriod.year, 365);
          case 'cancel' when old != null:
            _bought[user] = Subscription(
              open: old.open,
              endsAt: old.endsAt,
              source: old.source,
              period: old.period,
              manageUrl: old.manageUrl,
            );
          case 'end':
            _bought[user] = Subscription(open: false, endsAt: now);
            await store.moveTrialEnd(user, now);
          case 'restart':
            _bought.remove(user);
            await store.moveTrialEnd(
              user,
              now.add(const Duration(days: trialDays)),
            );
        }
        await store.setSubscription(user, _bought[user]);
        return Response.seeOther('/practice/$token');
      });
  }

  static String _html(String token, Map<String, Object?> now, DateTime time) {
    final open = now['status'] == 'active';
    String day(Object? time) => time == null ? '' : '$time'.substring(0, 10);
    final state = switch (now['status']) {
      'active' when now['will_renew'] == 1 =>
        'Subscribed, paid every ${now['period']}. Renews on ${day(now['renews_at'])}.',
      'active' => 'Cancelled. Stays open until ${day(now['renews_at'])}.',
      'trial' when DateTime.parse('${now['trial_ends_at']}').isAfter(time) =>
        'Free month, until ${day(now['trial_ends_at'])}.',
      _ => 'Not subscribed. The free month is over.',
    };
    String button(String action, String label) =>
        '<form method="post" action="/practice/$token/$action"><button>$label</button></form>';
    return '''
<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width">
<title>Practice payment</title><link rel="stylesheet" href="/pages.css">
<main><h1>Practice payment</h1>
<p>This page stands in for the real payment page. No card is needed and nothing is charged.</p>
<p class="now">$state</p>
${open ? button('cancel', 'Cancel the subscription') : button('month', r'Pretend to pay $9.99 a month') + button('year', r'Pretend to pay $59.99 a year')}
<h2>To try other moments</h2>
${button('end', 'End everything now')}
${button('restart', 'Start a new free month')}
<p>Then go back to the app. It updates by itself.</p></main></html>
''';
  }
}
