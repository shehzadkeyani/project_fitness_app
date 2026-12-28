import 'dart:async';
import 'dart:convert';

import 'package:fitness_core/fitness_core.dart';
import 'package:postgres/postgres.dart' show PgException;
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'api_error.dart';
import 'auth.dart';
import 'plan_service.dart';
import 'rate_limiter.dart';
import 'sync_store.dart';

const _maxBodyBytes = 1024 * 1024;

/// Builds the whole HTTP API. [log] receives one line per request holding only
/// the method, path, status, time taken and error code.
Handler buildApi({
  required SyncStore store,
  required TokenVerifier verifier,
  RateLimiter? limiter,
  int minimumAppBuild = 1,
  void Function(String line)? log,
}) {
  final limit = limiter ?? RateLimiter();

  Handler signedIn(
    Future<Object?> Function(Request request, String userId) body,
  ) => (request) async {
    final build = int.tryParse(request.headers['x-app-build'] ?? '');
    if (build != null && build < minimumAppBuild) {
      throw const ApiError(
        426,
        'update_required',
        'Please update the app to keep syncing',
      );
    }
    final header = request.headers['authorization'] ?? '';
    final userId = header.startsWith('Bearer ')
        ? await verifier.userId(header.substring(7))
        : null;
    if (userId == null) {
      throw const ApiError(401, 'signed_out', 'Please sign in again');
    }
    final wait = limit.check(userId);
    if (wait != null) {
      throw ApiError(
        429,
        'slow_down',
        'Too many requests. Try again shortly',
        headers: {'retry-after': '$wait'},
      );
    }
    return _json(200, await body(request, userId));
  };

  final router =
      Router(
          notFoundHandler: (_) =>
              throw const ApiError(404, 'not_found', 'Not found'),
        )
        ..get('/healthz', (Request _) => _json(200, {'ok': true}))
        ..get(
          '/v1/config',
          (Request _) => _json(200, {
            'minimum_app_build': minimumAppBuild,
            'features': <String, bool>{},
            'notice': null,
          }),
        )
        ..post(
          '/v1/sync/push',
          signedIn((request, userId) async {
            final body = await _readJson(request);
            final list = body['changes'];
            if (list is! List || list.length > maxPushChanges) {
              throw const ApiError(
                400,
                'invalid_request',
                'changes must be a list of up to $maxPushChanges',
              );
            }
            final List<Change> changes;
            try {
              changes = [for (final c in list) Change.fromJson(c)];
            } on InvalidRecord catch (e) {
              throw ApiError(400, 'invalid_request', e.message);
            }
            return (await store.push(userId, changes)).toJson();
          }),
        )
        ..get(
          '/v1/sync/pull',
          signedIn((request, userId) async {
            final query = request.url.queryParameters;
            final since = int.tryParse(query['since'] ?? '0');
            if (since == null || since < 0) {
              throw const ApiError(
                400,
                'invalid_request',
                'since must be zero or more',
              );
            }
            return (await store.pull(
              userId,
              since: since,
              full: query['full'] == '1',
            )).toJson();
          }),
        )
        ..post(
          '/v1/plans/weekly',
          signedIn(
            (request, userId) async => PlanService(store)
                .weekly(userId, PlanRequest.fromJson(await _readJson(request))),
          ),
        )
        ..get(
          '/v1/me/entitlement',
          signedIn((request, userId) => store.entitlement(userId)),
        );

  return (request) async {
    final timer = Stopwatch()..start();
    var code = '-';
    Response response;
    try {
      response = await router.call(request);
    } on ApiError catch (e) {
      code = e.code;
      response = _json(e.status, {
        'code': e.code,
        'message': e.message,
      }, e.headers);
    } on KeysUnavailable {
      code = 'keys_unavailable';
      response = _json(503, {
        'code': 'try_later',
        'message': 'Please try again shortly',
      });
    } on HijackException {
      rethrow;
    } catch (e) {
      // Never log the error text: database errors can quote the row.
      code = e is PgException ? 'database' : 'internal_${e.runtimeType}';
      response = _json(503, {
        'code': 'try_later',
        'message': 'Please try again shortly',
      });
    }
    log?.call(
      '${request.method} /${request.url.path} ${response.statusCode} ${timer.elapsedMilliseconds}ms $code',
    );
    return response;
  };
}

Response _json(
  int status,
  Object? body, [
  Map<String, String> headers = const {},
]) => Response(
  status,
  body: jsonEncode(body),
  headers: {
    'content-type': 'application/json',
    'cache-control': 'no-store',
    ...headers,
  },
);

Future<Map<String, Object?>> _readJson(Request request) async {
  final bytes = <int>[];
  await for (final chunk in request.read()) {
    bytes.addAll(chunk);
    if (bytes.length > _maxBodyBytes) {
      throw const ApiError(413, 'invalid_request', 'The request is too large');
    }
  }
  try {
    final body = jsonDecode(utf8.decode(bytes));
    if (body is Map<String, Object?>) return body;
  } on FormatException {
    // Falls through to the error below.
  }
  throw const ApiError(
    400,
    'invalid_request',
    'The body must be a JSON object',
  );
}
