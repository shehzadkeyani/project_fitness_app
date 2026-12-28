import 'dart:convert';

import 'package:fitness_core/fitness_core.dart';
import 'package:http/http.dart' as http;

import 'api_error.dart';

/// How often a subscription is paid.
enum BillingPeriod {
  month,
  year;

  static BillingPeriod parse(Object? value) =>
      values.asNameMap()[value] ??
      (throw const ApiError(
        400,
        'invalid_request',
        'period must be month or year',
      ));
}

/// A subscription as the store that sold it sees it.
class Subscription {
  const Subscription({
    required this.open,
    required this.endsAt,
    this.late = false,
    this.willRenew = false,
    this.source,
    this.period,
    this.manageUrl,
  });

  /// Whether it gives access now.
  final bool open;

  /// The last payment failed and the store is trying again.
  final bool late;
  final DateTime? endsAt;
  final bool willRenew;

  /// `apple`, `google` or `stripe`. Null when it was given for free.
  final String? source;
  final BillingPeriod? period;
  final Uri? manageUrl;
}

/// The entitlement record to keep, given the one so far and what was bought.
Map<String, Object?> entitlementAfter(
  Map<String, Object?> old,
  Subscription? bought,
  DateTime now,
) {
  final trialEnds = old['trial_ends_at']! as String;
  Map<String, Object?> record(
    String status, [
    DateTime? ends,
    Subscription? from,
  ]) => {
    'trial_ends_at': trialEnds,
    'status': status,
    'renews_at': ends == null ? null : formatInstant(ends),
    'source': from?.source,
    'will_renew': from == null ? null : (from.willRenew ? 1 : 0),
    'period': from?.period?.name,
  };
  if (bought != null && bought.open) {
    return record(bought.late ? 'grace' : 'active', bought.endsAt, bought);
  }
  if (DateTime.parse(trialEnds).isAfter(now)) return record('trial');
  final before = old['renews_at'] as String?;
  final ended =
      bought?.endsAt ?? (before == null ? null : DateTime.parse(before));
  // Never subscribed: the record keeps saying that the trial was all there was.
  if (bought == null && old['status'] == 'trial') return record('trial');
  // A refund ends a period early.
  return record('none', ended == null || ended.isAfter(now) ? now : ended);
}

/// Where subscriptions are sold and looked up.
abstract class Billing {
  /// The subscription that matters most, or null when there never was one.
  Future<Subscription?> find(String userId);

  /// The page where a computer pays. Null when nothing is sold there.
  Uri? checkout(String userId, {String? email, required BillingPeriod period});

  /// Before an account is deleted: stops payments where that is possible, and
  /// has the person's record removed.
  Future<void> forget(String userId);
}

/// The service did not answer as expected. Trying again later may help.
class BillingUnavailable implements Exception {}

/// Apple, Google and card subscriptions through one service. It knows people
/// by their random id only, and by the email address they pay with.
class RevenueCat implements Billing {
  RevenueCat({
    required this.project,
    required this.secretKey,
    this.purchaseLink,
    this.allowTestCards = false,
    http.Client? client,
    Uri? address,
  }) : _http = client ?? http.Client(),
       _base = address ?? Uri.parse('https://api.revenuecat.com/v2/');

  final String project;

  /// A version 2 secret key that may read and write customer information.
  final String secretKey;

  /// The Web Purchase Link, without the person at the end.
  final String? purchaseLink;

  /// Whether practice card payments count. Never in production.
  final bool allowTestCards;
  final http.Client _http;
  final Uri _base;

  static const _packages = {
    BillingPeriod.month: r'$rc_monthly',
    BillingPeriod.year: r'$rc_annual',
  };

  Future<Map<String, Object?>?> _call(
    String method,
    String path, {
    Map<String, String>? query,
  }) async {
    try {
      final request = http.Request(
        method,
        _base
            .resolve('projects/$project/$path')
            .replace(queryParameters: query),
      )..headers['authorization'] = 'Bearer $secretKey';
      final response = await http.Response.fromStream(await _http.send(request))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 404) return null;
      if (response.statusCode != 200) throw BillingUnavailable();
      return jsonDecode(response.body) as Map<String, Object?>;
    } on BillingUnavailable {
      rethrow;
    } catch (_) {
      throw BillingUnavailable();
    }
  }

  Future<List<Map<String, Object?>>> _subscriptions(String userId) async {
    final found = await _call(
      'GET',
      'customers/$userId/subscriptions',
      query: {'limit': '100'},
    );
    return ((found?['items'] ?? const <Object>[]) as List)
        .cast<Map<String, Object?>>();
  }

  @override
  Future<Subscription?> find(String userId) async {
    final all = [
      for (final s in await _subscriptions(userId))
        // Apple's reviewers and test groups buy with practice accounts that
        // only Apple and Google hand out. Anyone can type a practice card.
        if (allowTestCards ||
            s['environment'] == 'production' ||
            _source(s['store']) != 'stripe')
          _read(s),
    ];
    // Open ones first, then the one that lasts longest.
    final far = DateTime.utc(9999);
    all.sort((a, b) {
      if (a.open != b.open) return a.open ? -1 : 1;
      return (b.endsAt ?? far).compareTo(a.endsAt ?? far);
    });
    return all.firstOrNull;
  }

  static String? _source(Object? store) => switch (store) {
    'app_store' || 'mac_app_store' => 'apple',
    'play_store' => 'google',
    'promotional' => null,
    _ => 'stripe',
  };

  static DateTime? _time(Object? ms) =>
      ms is int ? DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true) : null;

  static Subscription _read(Map<String, Object?> s) {
    final start = _time(s['current_period_starts_at']);
    final end = _time(s['current_period_ends_at']);
    final url = s['management_url'];
    return Subscription(
      open: s['gives_access'] == true,
      late: s['status'] == 'in_grace_period',
      endsAt: _time(s['ends_at']) ?? end,
      willRenew: const {
        'will_renew',
        'will_change_product',
        'has_already_renewed',
      }.contains(s['auto_renewal_status']),
      source: _source(s['store']),
      period: start == null || end == null
          ? null
          : end.difference(start).inDays > 45
          ? BillingPeriod.year
          : BillingPeriod.month,
      manageUrl: url is String ? Uri.tryParse(url) : null,
    );
  }

  @override
  Uri? checkout(String userId, {String? email, required BillingPeriod period}) {
    final link = purchaseLink;
    if (link == null) return null;
    return Uri.parse('$link/$userId').replace(
      queryParameters: {'email': ?email, 'package_id': _packages[period]!},
    );
  }

  @override
  Future<void> forget(String userId) async {
    for (final s in await _subscriptions(userId)) {
      // Apple and Google let only the person cancel. The app says so.
      if (s['store'] == 'rc_billing' &&
          s['auto_renewal_status'] != 'will_not_renew' &&
          s['status'] != 'expired') {
        await _call('POST', 'subscriptions/${s['id']}/actions/cancel');
      }
    }
    await _call('DELETE', 'customers/$userId');
  }
}

/// Everyone a message from RevenueCat is about. A subscription can move from
/// one account to another, and then both have changed.
Set<String> peopleIn(Object? event) {
  if (event is! Map<String, Object?>) return const {};
  List<Object?> list(String field) =>
      event[field] is List ? event[field]! as List : const [];
  return {
    for (final id in [
      event['app_user_id'],
      event['original_app_user_id'],
      ...list('aliases'),
      ...list('transferred_from'),
      ...list('transferred_to'),
    ])
      if (isUuid(id)) '$id'.toLowerCase(),
  };
}
