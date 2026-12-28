import 'dart:async';
import 'dart:convert';

import 'package:fitness_core/fitness_core.dart';
import 'package:http/http.dart' as http;

import '../config.dart';

/// Why a sync attempt stopped.
sealed class SyncFailure implements Exception {}

/// No connection, or the server is having trouble. Trying again will help.
class Unreachable extends SyncFailure {
  Unreachable({this.retryAfter});
  final Duration? retryAfter;
}

/// The sign-in is no longer valid.
class SignedOut extends SyncFailure {}

/// This version of the app is too old to sync.
class UpdateRequired extends SyncFailure {}

/// The server will not make this plan: the trial is over, or something the
/// plan needs is missing.
class PlanRefused extends SyncFailure {
  PlanRefused({required this.needsSubscription});
  final bool needsSubscription;
}

/// Nothing in the food data has this barcode.
class FoodNotFound extends SyncFailure {}

/// The server has no packaged foods yet.
class FoodsNotLoaded extends SyncFailure {}

/// Why a subscription cannot be bought right now.
class CheckoutRefused extends SyncFailure {
  CheckoutRefused({required this.alreadySubscribed});
  final bool alreadySubscribed;
}

/// Hands out sign-in tokens. [refused] is a token the server turned down.
typedef TokenSource = Future<String> Function({String? refused});

class SyncApi {
  SyncApi({
    required this.baseUrl,
    required this.token,
    required http.Client client,
  }) : _http = client;

  final Uri baseUrl;
  final TokenSource token;
  final http.Client _http;

  Future<PushResult> push(List<Change> changes) async => PushResult.fromJson(
    await _call(
      'POST',
      '/v1/sync/push',
      body: {
        'changes': [for (final c in changes) c.toJson()],
      },
    ),
  );

  Future<PullResult> pull({required int since, required bool full}) async =>
      PullResult.fromJson(
        await _call(
          'GET',
          '/v1/sync/pull',
          query: {'since': '$since', if (full) 'full': '1'},
        ),
      );

  /// Asks for the plan of one week. It arrives with the next pull.
  Future<void> planWeek({
    required DateTime week,
    required DateTime today,
    required HealthLimits limits,
    required bool rebuild,
  }) => _call(
    'POST',
    '/v1/plans/weekly',
    body: {
      'week_start': formatDate(week),
      'today': formatDate(today),
      'limits': limits.toJson(),
      'rebuild': rebuild,
    },
  );

  /// Asks for the meals of one week. They arrive with the next pull.
  Future<void> planMeals({
    required DateTime week,
    required DateTime today,
    required FoodLimits limits,
    required bool pregnant,
    required bool rebuild,
  }) => _call(
    'POST',
    '/v1/plans/meals',
    body: {
      'week_start': formatDate(week),
      'today': formatDate(today),
      'limits': limits.toJson(),
      'pregnant': pregnant,
      'rebuild': rebuild,
    },
  );

  /// What was found, and how much food data the server has to look in.
  Future<({List<Food> foods, FoodListState list})> searchFoods(
    String text,
  ) async {
    final answer = await _call('GET', '/v1/foods/search', query: {'q': text});
    return (
      foods: [
        for (final f in answer['foods']! as List)
          Food.fromJson(f as Map<String, Object?>),
      ],
      list: FoodListState.fromWire(answer['list']),
    );
  }

  /// Throws [FoodNotFound] when the product is not known, and
  /// [FoodsNotLoaded] when the server cannot know it yet.
  Future<Food> foodByBarcode(String code) async =>
      Food.fromJson(await _call('GET', '/v1/foods/barcode/$code'));

  /// Has the server ask the stores now. The answer arrives with the next pull.
  Future<void> refreshEntitlement() =>
      _call('POST', '/v1/me/entitlement/refresh');

  /// The page where this person can pay. [period] is `month` or `year`.
  Future<Uri> checkout(String period) async => Uri.parse(
    (await _call(
          'POST',
          '/v1/billing/checkout',
          body: {'period': period},
        ))['url']!
        as String,
  );

  /// Where a card subscription can be changed or cancelled.
  Future<Uri?> manageSubscription() async {
    final url = (await _call('GET', '/v1/billing/manage'))['url'];
    return url is String ? Uri.tryParse(url) : null;
  }

  Future<void> deleteAccount() => _call('DELETE', '/v1/me');

  Future<Map<String, Object?>> _call(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, Object?>? body,
  }) async {
    String? refused;
    while (true) {
      final bearer = await token(refused: refused);
      final http.Response response;
      try {
        final request =
            http.Request(
                method,
                baseUrl.replace(path: path, queryParameters: query),
              )
              ..headers['authorization'] = 'Bearer $bearer'
              ..headers['x-app-build'] = '$appBuild';
        if (body != null) {
          request.headers['content-type'] = 'application/json';
          request.body = jsonEncode(body);
        }
        response = await _http
            .send(request)
            .then(http.Response.fromStream)
            .timeout(const Duration(seconds: 30));
      } on Exception {
        throw Unreachable();
      }
      switch (response.statusCode) {
        case 200:
          try {
            return jsonDecode(utf8.decode(response.bodyBytes))
                as Map<String, Object?>;
          } on FormatException {
            // The answer was cut short, or a Wi-Fi sign-in page replied.
            throw Unreachable();
          }
        case 401 when refused == null:
          refused = bearer;
        case 401:
          throw SignedOut();
        case 402:
          throw PlanRefused(needsSubscription: true);
        case 400 || 409 when path.startsWith('/v1/plans/'):
          throw PlanRefused(needsSubscription: false);
        case 409 when path == '/v1/billing/checkout':
          throw CheckoutRefused(
            alreadySubscribed: response.body.contains('already_subscribed'),
          );
        case 404 when path.startsWith('/v1/foods/barcode/'):
          throw response.body.contains('foods_not_loaded')
              ? FoodsNotLoaded()
              : FoodNotFound();
        case 426:
          throw UpdateRequired();
        default:
          final seconds = int.tryParse(response.headers['retry-after'] ?? '');
          throw Unreachable(
            retryAfter: seconds == null ? null : Duration(seconds: seconds),
          );
      }
    }
  }
}
