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
