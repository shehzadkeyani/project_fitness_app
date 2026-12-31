import 'package:fitness_core/fitness_core.dart';
import 'package:postgres/postgres.dart' show PgException;
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'account_removal.dart';
import 'api_error.dart';
import 'auth.dart';
import 'billing.dart';
import 'content_api.dart';
import 'content_store.dart';
import 'food_store.dart';
import 'http_helpers.dart';
import 'meal_plan_service.dart';
import 'plan_service.dart';
import 'practice_billing.dart';
import 'public_pages.dart';
import 'rate_limiter.dart';
import 'sync_store.dart';
import 'video_files.dart';
import 'web_app.dart';
import 'web_videos.dart';

/// Builds the whole HTTP API. [log] receives one line per request holding only
/// the method, path, status, time taken and error code.
Handler buildApi({
  required SyncStore store,
  required TokenVerifier verifier,
  required ContentStore content,
  required FoodStore foods,
  required VideoFiles videos,
  WebVideoFinder? finder,
  required ContentSettings contentSettings,
  required PublicPages pages,
  WebApp? webApp,
  Billing? billing,
  SignInAdmin? signIn,
  String? webhookSecret,
  RateLimiter? limiter,
  RateLimiter? searchLimiter,
  RateLimiter? billingLimiter,
  int minimumAppBuild = 1,
  void Function(String line)? log,
}) {
  final limit = limiter ?? RateLimiter();
  // Searching costs the database more than anything else here.
  final searchLimit = searchLimiter ?? RateLimiter(limit: 60);
  // Each of these asks an outside service.
  final billingLimit = billingLimiter ?? RateLimiter(limit: 10);
  final removal = AccountRemoval(store, billing: billing, signIn: signIn);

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
        )
        ..post(
          '/v1/me/entitlement/refresh',
          signedIn(
            (request, userId) async => billing == null
                ? store.entitlement(userId)
                : store.setSubscription(userId, await billing.find(userId)),
            also: billingLimit,
          ),
        )
        ..post(
          '/v1/billing/checkout',
          signedIn((request, userId) async {
            final period = BillingPeriod.parse(
              (await readJson(request))['period'],
            );
            // Asked afresh, so that nobody pays twice for the same thing.
            final now = billing == null
                ? await store.entitlement(userId)
                : await store.setSubscription(
                    userId,
                    await billing.find(userId),
                  );
            if (now['status'] == 'active' || now['status'] == 'grace') {
              throw const ApiError(
                409,
                'already_subscribed',
                'You already have a subscription',
              );
            }
            final page = billing?.checkout(
              userId,
              email: (await verifier.identify(bearer(request)!))?.email,
              period: period,
            );
            if (page == null) {
              throw const ApiError(
                409,
                'billing_closed',
                'Subscriptions are not open yet',
              );
            }
            return {'url': '$page'};
          }, also: billingLimit),
        )
        ..get(
          '/v1/billing/manage',
          signedIn(
            (request, userId) async => {
              'url': (await billing?.find(userId))?.manageUrl?.toString(),
            },
            also: billingLimit,
          ),
        )
        ..post('/v1/webhooks/revenuecat', (Request request) async {
          if (billing == null ||
              webhookSecret == null ||
              !sameText(request.headers['authorization'], webhookSecret)) {
            throw const ApiError(401, 'signed_out', 'Not allowed');
          }
          // The message only says whose subscription changed. What it is now
          // always comes from asking, so a false or late one does no harm.
          final event = (await readJson(request))['event'];
          for (final user in peopleIn(event)) {
            if (await store.knows(user)) {
              await store.setSubscription(user, await billing.find(user));
            }
          }
          return jsonResponse(200, {'ok': true});
        })
        ..delete(
          '/v1/me',
          signedIn((request, userId) async {
            await removal.remove(userId);
            // Kept 30 days in the logs, longer than any backup, to delete the
            // account again after a restore. See server/README.md.
            log?.call('account deleted $userId');
            return {'deleted': true};
          }),
        );

  if (billing is PracticeBilling) billing.addRoutes(router, store);
  pages.addRoutes(router);
  webApp?.addRoutes(router);

  addContentRoutes(
    router,
    store: content,
    foods: foods,
    videos: videos,
    verifier: verifier,
    settings: contentSettings,
    finder: finder,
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
    } on BillingUnavailable {
      code = 'billing_unavailable';
      response = jsonResponse(503, {
        'code': 'try_later',
        'message': 'Please try again shortly',
      });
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
      // The path never holds what someone searched for. A practice page's
      // address works like a password.
      '${request.method} /${request.url.path.replaceFirst(RegExp('^practice/[^/]+'), 'practice/_')} ${response.statusCode} ${timer.elapsedMilliseconds}ms $code',
    );
    return response;
  };
}
