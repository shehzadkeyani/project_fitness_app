import 'package:fitness_core/fitness_core.dart';
import 'package:postgres/postgres.dart' show PgException;
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'api_error.dart';
import 'auth.dart';
import 'content_api.dart';
import 'content_store.dart';
import 'food_store.dart';
import 'http_helpers.dart';
import 'meal_plan_service.dart';
import 'plan_service.dart';
import 'rate_limiter.dart';
import 'sync_store.dart';
import 'video_files.dart';

/// Builds the whole HTTP API. [log] receives one line per request holding only
/// the method, path, status, time taken and error code.
Handler buildApi({
  required SyncStore store,
  required TokenVerifier verifier,
  required ContentStore content,
  required FoodStore foods,
  required VideoFiles videos,
  required ContentSettings contentSettings,
  RateLimiter? limiter,
  RateLimiter? searchLimiter,
  int minimumAppBuild = 1,
  void Function(String line)? log,
}) {
  final limit = limiter ?? RateLimiter();
  // Searching costs the database more than anything else here.
  final searchLimit = searchLimiter ?? RateLimiter(limit: 60);

  Handler signedIn(
    Future<Object?> Function(Request request, String userId) body, {
    RateLimiter? also,
  }) => (request) async {
    final build = int.tryParse(request.headers['x-app-build'] ?? '');
    if (build != null && build < minimumAppBuild) {
      throw const ApiError(
        426,
        'update_required',
        'Please update the app to keep syncing',
      );
    }
    final token = bearer(request);
    final userId = token == null ? null : await verifier.userId(token);
    if (userId == null) {
      throw const ApiError(401, 'signed_out', 'Please sign in again');
    }
    final wait = limit.check(userId) ?? also?.check(userId);
    if (wait != null) {
      throw ApiError(
        429,
        'slow_down',
        'Too many requests. Try again shortly',
        headers: {'retry-after': '$wait'},
      );
    }
    return jsonResponse(200, await body(request, userId));
  };

  final router =
      Router(
          notFoundHandler: (_) =>
              throw const ApiError(404, 'not_found', 'Not found'),
        )
        ..get('/healthz', (Request _) => jsonResponse(200, {'ok': true}))
        ..get(
          '/v1/config',
          (Request _) => jsonResponse(200, {
            'minimum_app_build': minimumAppBuild,
            'features': <String, bool>{},
            'notice': null,
          }),
        )
        ..post(
          '/v1/sync/push',
          signedIn((request, userId) async {
            final body = await readJson(request);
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
          signedIn((request, userId) async {
            final wanted = PlanRequest.fromJson(await readJson(request));
            await content.refreshLibrary();
            return PlanService(store).weekly(userId, wanted);
          }),
        )
        ..post(
          '/v1/plans/meals',
          signedIn((request, userId) async {
            final wanted = MealPlanRequest.fromJson(await readJson(request));
            await content.refreshLibrary();
            return MealPlanService(store).weekly(userId, wanted);
          }),
        )
        ..get(
          '/v1/foods/search',
          signedIn((request, _) async {
            final text = request.url.queryParameters['q'] ?? '';
            if (text.length > 100) {
              throw const ApiError(
                400,
                'invalid_request',
                'The search is too long',
              );
            }
            return {
              'foods': [for (final f in await foods.search(text)) f.toJson()],
              'list': (await foods.state()).wire,
            };
          }, also: searchLimit),
        )
        ..get(
          '/v1/foods/barcode/<code>',
          signedIn((request, _) async {
            final code = normalBarcode(request.params['code']!);
            final food = code == null ? null : await foods.byBarcode(code);
            if (food == null) {
              if (await foods.state() != FoodListState.all) {
                throw const ApiError(
                  404,
                  'foods_not_loaded',
                  'The packaged foods are not loaded yet',
                );
              }
              throw const ApiError(
                404,
                'food_not_found',
                'This product is not in the food data',
              );
            }
            return food.toJson();
          }, also: searchLimit),
        )
        ..get(
          '/v1/me/entitlement',
          signedIn((request, userId) => store.entitlement(userId)),
        );

  addContentRoutes(
    router,
    store: content,
    foods: foods,
    videos: videos,
    verifier: verifier,
    settings: contentSettings,
  );

  return (request) async {
    final timer = Stopwatch()..start();
    var code = '-';
    Response response;
    try {
      response = await router.call(request);
    } on ApiError catch (e) {
      code = e.code;
      await discardBody(request);
      response = jsonResponse(e.status, {
        'code': e.code,
        'message': e.message,
      }, e.headers);
    } on KeysUnavailable {
      code = 'keys_unavailable';
      response = jsonResponse(503, {
        'code': 'try_later',
        'message': 'Please try again shortly',
      });
    } on HijackException {
      rethrow;
    } catch (e) {
      // Never log the error text: database errors can quote the row.
      code = e is PgException ? 'database' : 'internal_${e.runtimeType}';
      response = jsonResponse(503, {
        'code': 'try_later',
        'message': 'Please try again shortly',
      });
    }
    log?.call(
      // The path never holds what someone searched for.
      '${request.method} /${request.url.path} ${response.statusCode} ${timer.elapsedMilliseconds}ms $code',
    );
    return response;
  };
}
