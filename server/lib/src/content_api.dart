import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'api_error.dart';
import 'auth.dart';
import 'content_store.dart';
import 'food_store.dart';
import 'http_helpers.dart';
import 'video_files.dart';
import 'web_videos.dart';

/// What the content manager needs besides the database.
class ContentSettings {
  const ContentSettings({
    required this.page,
    required this.authUrl,
    this.authKey = '',
    this.needSecondStep = true,
  });

  /// The folder with the web page.
  final Directory page;

  /// Where the page signs people in, as the browser reaches it.
  final String authUrl;
  final String authKey;

  /// Whether an authenticator app is required. Only off for local use.
  final bool needSecondStep;
}

const _pageTypes = {
  'index.html': 'text/html; charset=utf-8',
  'app.js': 'text/javascript; charset=utf-8',
  'style.css': 'text/css; charset=utf-8',
};

/// Adds the content manager and the published content to [router].
void addContentRoutes(
  Router router, {
  required ContentStore store,
  required FoodStore foods,
  required VideoFiles videos,
  required TokenVerifier verifier,
  required ContentSettings settings,
  WebVideoFinder? finder,
}) {
  final webVideos = finder ?? WebVideoFinder();
  Future<Manager> manager(Request request, Set<ContentRole> allowed) async {
    final person = await verifier.identify(bearer(request) ?? '');
    if (person == null) {
      throw const ApiError(401, 'signed_out', 'Please sign in again');
    }
    final email = person.email?.toLowerCase();
    final role = email == null ? null : await store.roleOf(email);
    if (role == null) {
      throw const ApiError(
        403,
        'no_access',
        'This address has no access to the content manager',
      );
    }
    if (settings.needSecondStep && !person.secondStep) {
      throw const ApiError(
        403,
        'second_step',
        'Confirm with your authenticator app',
      );
    }
    if (!allowed.contains(role)) {
      throw const ApiError(403, 'not_allowed', 'Your role cannot do this');
    }
    return (email: email!, role: role);
  }

  Handler as(
    Set<ContentRole> roles,
    Future<Object?> Function(Request request, Manager who) body,
  ) =>
      (request) async =>
          jsonResponse(200, await body(request, await manager(request, roles)));

  const everyone = {...ContentRole.values};
  const editors = {ContentRole.owner, ContentRole.editor};
  const reviewers = {ContentRole.owner, ContentRole.reviewer};
  const owners = {ContentRole.owner};
  String id(Request r) => r.params['id']!;
  ContentKind kind(Request r) => ContentKind.fromPath(r.params['kind'])!;
  const items = '/v1/manage/<kind|exercises|recipes>';

  Future<Response> page(Request request, String name) async {
    final type = _pageTypes[name];
    if (type == null) throw const ApiError(404, 'not_found', 'Not found');
    final auth = Uri.parse(settings.authUrl).origin;
    return Response.ok(
      await File('${settings.page.path}/$name').readAsString(),
      headers: {
        'content-type': type,
        'cache-control': 'no-cache',
        'x-content-type-options': 'nosniff',
        'referrer-policy': 'no-referrer',
        'content-security-policy':
            "default-src 'none'; script-src 'self'; style-src 'self'; "
            "img-src 'self' data:; media-src 'self'; "
            "connect-src 'self' $auth; frame-src 'self'; frame-ancestors 'none'; "
            "base-uri 'none'; form-action 'none'",
      },
    );
  }

  router
    ..get('/v1/content', (Request request) async {
      final known = int.tryParse(request.url.queryParameters['known'] ?? '');
      final content = await store.published(known: known);
      return jsonResponse(200, content ?? {'version': known});
    })
    ..get('/v1/media/<name>', videos.serve)
    ..get('/watch/<site>/<id>', watchPage)
    ..get('/manage', (Request _) => Response.movedPermanently('/manage/'))
    ..get('/manage/', (Request r) => page(r, 'index.html'))
    ..get(
      '/manage/settings.json',
      (Request _) => jsonResponse(200, {
        'auth_url': settings.authUrl,
        'auth_key': settings.authKey,
        'second_step': settings.needSecondStep,
      }),
    )
    ..get('/manage/<name>', page)
    ..get(
      '/v1/manage/me',
      as(
        everyone,
        (_, who) async => {'email': who.email, 'role': who.role.name},
      ),
    )
    ..get(
      items,
      as(everyone, (r, _) async => {'items': await store.library(kind(r))}),
    )
    ..get('$items/<id>', as(everyone, (r, _) => store.item(kind(r), id(r))))
    ..put(
      '$items/<id>/draft',
      as(
        editors,
        (r, who) async =>
            store.saveDraft(who, kind(r), id(r), (await readJson(r))['data']),
      ),
    )
    ..delete(
      '$items/<id>/draft',
      as(editors, (r, who) => store.discardDraft(who, kind(r), id(r))),
    )
    ..post(
      '$items/<id>/check',
      as(
        reviewers,
        (r, who) async =>
            store.check(who, kind(r), id(r), text(await readJson(r), 'name')),
      ),
    )
    ..post(
      '$items/<id>/publish',
      as(owners, (r, who) => store.publish(who, kind(r), id(r))),
    )
    ..post(
      '$items/<id>/restore',
      as(
        owners,
        (r, who) async => store.restore(
          who,
          kind(r),
          id(r),
          number(await readJson(r), 'version'),
        ),
      ),
    )
    ..post(
      '$items/<id>/hidden',
      as(
        owners,
        (r, who) async => store.setHidden(
          who,
          kind(r),
          id(r),
          (await readJson(r))['hidden'] == true,
        ),
      ),
    )
    ..get(
      '/v1/manage/foods',
      as(everyone, (r, _) async {
        final asked = r.url.queryParameters;
        final ids = [
          for (final id in (asked['ids'] ?? '').split(',').take(100))
            ?int.tryParse(id),
        ];
        final found = ids.isEmpty
            ? await foods.search(asked['q'] ?? '')
            : await foods.byIds(ids);
        return {
          'foods': [for (final f in found) f.toJson()],
        };
      }),
    )
    ..post(
      '/v1/manage/videos',
      as(editors, (r, who) async {
        final body = await readJson(r);
        final bytes = number(body, 'bytes');
        final name = text(body, 'name');
        if (bytes < 1 || bytes > maxVideoBytes) {
          throw const ApiError(
            413,
            'invalid_request',
            'A video can be up to 500 MB',
          );
        }
        return {
          'id': await store.addVideo(
            who,
            name.length > 200 ? name.substring(0, 200) : name,
            bytes,
          ),
          'received': 0,
        };
      }),
    )
    ..get(
      '/v1/manage/videos/<id>',
      as(
        everyone,
        (r, _) async => {
          ...await store.video(id(r)),
          'received': await videos.received(id(r)),
        },
      ),
    )
    ..put(
      '/v1/manage/videos/<id>/data',
      as(editors, (r, _) async {
        final offset = int.tryParse(r.url.queryParameters['offset'] ?? '');
        if (offset == null || offset < 0) {
          throw const ApiError(400, 'invalid_request', 'offset is needed');
        }
        return {'received': await videos.append(id(r), offset, r.read())};
      }),
    )
    ..put(
      '/v1/manage/videos/<id>/credit',
      as(editors, (r, who) async {
        final body = await readJson(r);
        return store.videoCredit(
          who,
          id(r),
          source: text(body, 'source'),
          license: text(body, 'license'),
        );
      }),
    )
    ..post(
      '/v1/manage/web-video',
      as(
        editors,
        (r, _) async => webVideos.find(text(await readJson(r), 'url')),
      ),
    )
    ..get(
      '/v1/manage/people',
      as(owners, (_, _) async => {'people': await store.people()}),
    )
    ..post(
      '/v1/manage/people',
      as(owners, (r, who) async {
        final body = await readJson(r);
        final role = body['role'];
        if (role != null && ContentRole.values.asNameMap()[role] == null) {
          throw const ApiError(400, 'invalid_request', 'Choose a role');
        }
        await store.setPerson(
          who,
          text(body, 'email'),
          role == null ? null : ContentRole.values.byName(role as String),
        );
        return {'people': await store.people()};
      }),
    );
}
