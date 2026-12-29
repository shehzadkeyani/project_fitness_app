import 'dart:convert';

import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/fitness_server.dart';
import 'package:fitness_server/testing.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  const id = 'dQw4w9WgXcQ';
  const clip = 'https://www.tiktok.com/@coach/video/6718335390845095173';
  late TestBackend backend;
  final asked = <Uri>[];
  late http.Response Function(Uri url) site;

  setUpAll(() async {
    backend = await TestBackend.start(
      migrations: 'migrations',
      finder: WebVideoFinder(
        client: MockClient((request) async {
          asked.add(request.url);
          return site(request.url);
        }),
      ),
    );
  });
  setUp(asked.clear);
  tearDownAll(() => backend.stop());
  tearDown(() => publishExercises(const []));

  Future<(int, Map<String, Object?>)> call(
    String method,
    String path, [
    Object? body,
    String as = contentOwner,
  ]) async {
    final request = http.Request(method, backend.url.resolve(path));
    final token = testToken(newId(), email: as, secondStep: true);
    request.headers['authorization'] = 'Bearer $token';
    if (body != null) request.body = jsonEncode(body);
    final response = await http.Response.fromStream(await request.send());
    return (
      response.statusCode,
      jsonDecode(response.body) as Map<String, Object?>,
    );
  }

  Future<Map<String, Object?>> find(String url) async {
    final (status, answer) = await call('POST', '/v1/manage/web-video', {
      'url': url,
    });
    expect(status, 200, reason: '$answer');
    return answer;
  }

  test('a video that may be embedded comes with its title', () async {
    site = (_) => http.Response('{"title":"Squat","author_name":"Coach"}', 200);
    final answer = await find('https://youtu.be/$id?si=x&t=5');
    expect(answer['url'], 'https://www.youtube.com/watch?v=$id&t=5s');
    expect(answer['can_embed'], isTrue);
    expect(answer['player'], '/watch/youtube/$id?start=5');
    expect((answer['title'], answer['author']), ('Squat', 'Coach'));
    expect(answer['problem'], isNull);
    expect(asked.single.host, 'www.youtube.com');
  });

  test('a video that may not be embedded stays a link', () async {
    for (final status in [401, 403, 404]) {
      site = (_) => http.Response('no', status);
      final answer = await find('https://youtu.be/$id');
      expect(answer['can_embed'], isFalse);
      expect(answer['player'], isNull);
      expect(answer['problem'], isNotEmpty);
    }
  });

  test('a site that does not answer does not stand in the way', () async {
    site = (_) => throw http.ClientException('offline');
    final answer = await find(clip);
    expect(answer['can_embed'], isTrue);
    expect(answer['problem'], contains('Check that it plays'));
  });

  test('a TikTok answer without details comes with a warning', () async {
    site = (_) => http.Response('{"version":"1.0","type":"video"}', 200);
    final answer = await find(clip);
    expect(answer['can_embed'], isTrue);
    expect(answer['problem'], contains('private or removed'));
  });

  test('a short TikTok link is followed, but only on TikTok', () async {
    site = (url) => url.host == 'vm.tiktok.com'
        ? http.Response('', 301, headers: {'location': '$clip?_r=1'})
        : http.Response('{"title":"Row"}', 200);
    expect((await find('https://vm.tiktok.com/ZMabc/'))['url'], clip);

    asked.clear();
    site = (_) =>
        http.Response('', 301, headers: {'location': 'https://10.0.0.1/'});
    final answer = await find('https://vm.tiktok.com/ZMabc/');
    expect(answer['can_embed'], isFalse);
    expect(answer['problem'], isNotEmpty);
    expect([for (final u in asked) u.host], ['vm.tiktok.com']);
  });

  test('other websites are never contacted', () async {
    site = (_) => fail('contacted');
    final answer = await find('https://www.instagram.com/reel/abc/');
    expect((answer['can_embed'], answer['place']), (false, 'instagram.com'));
    expect(asked, isEmpty);
    final (status, _) = await call('POST', '/v1/manage/web-video', {
      'url': 'http://169.254.169.254/',
    });
    expect(status, 400);
    final (refused, _) = await call('POST', '/v1/manage/web-video', {
      'url': clip,
    }, 'stranger@example.com');
    expect(refused, 403);
  });

  test('a published web video reaches the apps', () async {
    const at = '/v1/manage/exercises/barbell-deadlift';
    final data = {
      ...exerciseToJson(builtInExercises['barbell-deadlift']!),
      'web_video': {'url': clip, 'embed': true},
    };
    Future<void> ok(String method, String path, [Object? body]) async {
      final (status, answer) = await call(method, path, body);
      expect(status, 200, reason: '$answer');
    }

    await ok('PUT', '$at/draft', {'data': data});
    // Nobody has to check the safety answers again for a video.
    await ok('POST', '$at/publish', {});
    final (_, content) = await call('GET', '/v1/content');
    final sent = (content['exercises']! as List).single;
    expect(exerciseFromJson(sent).webVideo!.embed, isTrue);
    final (_, library) = await call('GET', '/v1/manage/exercises');
    expect(
      (library['items']! as List).cast<Map<String, Object?>>().singleWhere(
        (e) => e['id'] == 'barbell-deadlift',
      )['video'],
      isTrue,
    );
  });

  test('the player page holds only the official players', () async {
    final page = await http.get(
      backend.url.resolve('/watch/youtube/$id?start=5&play=1'),
    );
    expect(page.statusCode, 200);
    expect(
      page.body,
      contains('src="https://www.youtube-nocookie.com/embed/$id?'),
    );
    expect(page.body, contains('start=5'));
    expect(page.body, contains('autoplay=1'));
    // Without this YouTube shows an error instead of the video.
    expect(page.headers['referrer-policy'], 'strict-origin-when-cross-origin');
    final tiktok = await http.get(
      backend.url.resolve('/watch/tiktok/6718335390845095173'),
    );
    expect(tiktok.body, contains('www.tiktok.com/player/v1/67183'));
    for (final path in [
      '/watch/vimeo/$id',
      '/watch/youtube/short',
      '/watch/tiktok/$id',
      '/watch/youtube/%22%3E%3Cscript%3E',
      '/watch/youtube/$id%26x=1',
    ]) {
      final response = await http.get(backend.url.resolve(path));
      expect(response.statusCode, 404, reason: path);
    }
  });
}
