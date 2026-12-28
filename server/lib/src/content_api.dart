import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'api_error.dart';
import 'auth.dart';
import 'content_store.dart';
import 'http_helpers.dart';
import 'video_files.dart';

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
  required VideoFiles videos,
  required TokenVerifier verifier,
  required ContentSettings settings,
}) {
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
            "connect-src 'self' $auth; frame-ancestors 'none'; "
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
      '/v1/manage/exercises',
      as(everyone, (_, _) async => {'exercises': await store.library()}),
    )
    ..get(
      '/v1/manage/exercises/<id>',
      as(everyone, (r, _) => store.exercise(id(r))),
    )
    ..put(
      '/v1/manage/exercises/<id>/draft',
      as(
        editors,
        (r, who) async =>
            store.saveDraft(who, id(r), (await readJson(r))['data']),
      ),
    )
    ..delete(
      '/v1/manage/exercises/<id>/draft',
      as(editors, (r, who) => store.discardDraft(who, id(r))),
    )
    ..post(
      '/v1/manage/exercises/<id>/check',
      as(
        reviewers,
        (r, who) async =>
            store.check(who, id(r), text(await readJson(r), 'name')),
      ),
    )
    ..post(
      '/v1/manage/exercises/<id>/publish',
      as(owners, (r, who) => store.publish(who, id(r))),
    )
    ..post(
      '/v1/manage/exercises/<id>/restore',
      as(
        owners,
        (r, who) async =>
            store.restore(who, id(r), number(await readJson(r), 'version')),
      ),
    )
    ..post(
      '/v1/manage/exercises/<id>/hidden',
      as(
        owners,
        (r, who) async =>
            store.setHidden(who, id(r), (await readJson(r))['hidden'] == true),
      ),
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
