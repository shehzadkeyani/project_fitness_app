import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/fitness_server.dart';
import 'package:fitness_server/testing.dart';
import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

void main() {
  late TestBackend backend;
  late Uint8List clip;

  setUpAll(() async {
    backend = await TestBackend.start(migrations: 'migrations');
    final folder = Directory.systemTemp.createTempSync('clip');
    final file = '${folder.path}/clip.mov';
    final made = await Process.run('ffmpeg', [
      ...['-v', 'error', '-f', 'lavfi'],
      ...['-i', 'testsrc=duration=2:size=1920x1080:rate=10', file],
    ]).then((r) => r.exitCode == 0, onError: (_) => false);
    // Without ffmpeg the server takes MP4 files as they are.
    clip = made
        ? File(file).readAsBytesSync()
        : Uint8List.fromList([
            ...[0, 0, 0, 32],
            ...'ftypisom'.codeUnits,
            ...List.filled(9000, 7),
          ]);
    folder.deleteSync(recursive: true);
  });
  tearDownAll(() => backend.stop());
  tearDown(() => publishExercises(const []));

  Future<(int, Map<String, Object?>)> call(
    String method,
    String path, {
    Object? body,
    String? as = contentOwner,
    bool secondStep = true,
    List<int>? bytes,
  }) async {
    final request = http.Request(method, backend.url.resolve(path));
    if (as != null) {
      final token = testToken(newId(), email: as, secondStep: secondStep);
      request.headers['authorization'] = 'Bearer $token';
    }
    if (body != null) request.body = jsonEncode(body);
    if (bytes != null) request.bodyBytes = bytes;
    final response = await http.Response.fromStream(await request.send());
    return (
      response.statusCode,
      jsonDecode(response.body) as Map<String, Object?>,
    );
  }

  Future<Map<String, Object?>> ok(
    String method,
    String path, {
    Object? body,
    String as = contentOwner,
    List<int>? bytes,
  }) async {
    final (status, answer) = await call(
      method,
      path,
      body: body,
      as: as,
      bytes: bytes,
    );
    expect(status, 200, reason: '$method $path $answer');
    return answer;
  }

  Map<String, Object?> changed(String id, Map<String, Object?> by) => {
    'data': {...exerciseToJson(builtInExercises[id]!), ...by},
  };

  test('only invited people with a second step get in', () async {
    const path = '/v1/manage/exercises';
    expect((await call('GET', path, as: null)).$1, 401);
    final (status, answer) = await call('GET', path, as: 'someone@else.com');
    expect((status, answer['code']), (403, 'no_access'));
    final (late, wait) = await call('GET', path, secondStep: false);
    expect((late, wait['code']), (403, 'second_step'));
    expect((await call('GET', path, as: 'Owner@Example.com')).$1, 200);
  });

  test('each role can do only its own part', () async {
    const editor = 'ed@example.com', trainer = 'tr@example.com';
    await ok(
      'POST',
      '/v1/manage/people',
      body: {'email': editor, 'role': 'editor'},
    );
    await ok(
      'POST',
      '/v1/manage/people',
      body: {'email': trainer, 'role': 'reviewer'},
    );
    const path = '/v1/manage/exercises/goblet-squat';
    final id = builtInExercises.keys.firstWhere((k) => k.contains('squat'));
    final at = path.replaceFirst('goblet-squat', id);
    final draft = changed(id, {'level': 3});
    expect((await call('PUT', '$at/draft', body: draft, as: trainer)).$1, 403);
    await ok('PUT', '$at/draft', body: draft, as: editor);
    expect(
      (await call('POST', '$at/check', body: {'name': 'Ed'}, as: editor)).$1,
      403,
    );
    await ok('POST', '$at/check', body: {'name': 'Tara Trainer'}, as: trainer);
    for (final who in [editor, trainer]) {
      expect((await call('POST', '$at/publish', body: {}, as: who)).$1, 403);
      expect((await call('GET', '/v1/manage/people', as: who)).$1, 403);
    }
    await ok('DELETE', '$at/draft', as: editor);
    await ok(
      'POST',
      '/v1/manage/people',
      body: {'email': editor, 'role': null},
    );
    expect((await call('GET', at, as: editor)).$1, 403);
  });

  test('a safety change waits for a trainer, a text change does not', () async {
    const at = '/v1/manage/exercises/bench-press';
    var now = await ok(
      'PUT',
      '$at/draft',
      body: changed('bench-press', {'name': 'Barbell bench press!'}),
    );
    expect(now['needs_check'], isFalse);
    await ok('POST', '$at/publish', body: {});

    now = await ok(
      'PUT',
      '$at/draft',
      body: changed('bench-press', {
        'strains': ['wrists', 'shoulders', 'neck'],
      }),
    );
    expect(now['needs_check'], isTrue);
    expect((await call('POST', '$at/publish', body: {})).$1, 409);
    await ok('POST', '$at/check', body: {'name': 'Tara Trainer'});
    // Changing it again asks for a new look.
    await ok(
      'PUT',
      '$at/draft',
      body: changed('bench-press', {
        'strains': ['neck'],
      }),
    );
    expect((await call('POST', '$at/publish', body: {})).$1, 409);
    await ok('POST', '$at/check', body: {'name': 'Tara Trainer'});
    now = await ok('POST', '$at/publish', body: {});
    expect((now['live']! as Map)['strains'], ['neck']);
    expect(now['live_version'], 2);

    // One click back, and back to the built-in one.
    now = await ok('POST', '$at/restore', body: {'version': 1});
    expect((now['live']! as Map)['name'], 'Barbell bench press!');
    now = await ok('POST', '$at/restore', body: {'version': 0});
    expect(
      (now['live']! as Map)['name'],
      builtInExercises['bench-press']!.name,
    );
    expect((now['changes']! as List).map((c) => (c as Map)['who']).toSet(), {
      contentOwner,
    });
  });

  test(
    'a new exercise reaches apps and new plans, and can be hidden',
    () async {
      const id = 'test-curl', at = '/v1/manage/exercises/$id';
      final curl = exerciseToJson(
        builtInExercises.values.firstWhere((e) => e.slot == Slot.biceps),
      );
      // Unfinished drafts can be saved, not published.
      var now = await ok(
        'PUT',
        '$at/draft',
        body: {
          'data': {...curl, 'id': id, 'name': 'Test curl', 'gentle': null},
        },
      );
      expect(((now['problems']! as List).first as Map)['field'], 'gentle');
      expect((await call('POST', '$at/check', body: {'name': 'Tara'})).$1, 409);
      now = await ok(
        'PUT',
        '$at/draft',
        body: {
          'data': {...curl, 'id': id, 'name': 'Test curl'},
        },
      );
      await ok('POST', '$at/check', body: {'name': 'Tara'});
      await ok('POST', '$at/publish', body: {});

      final content = await ok('GET', '/v1/content');
      expect(
        (content['exercises']! as List).map((e) => (e as Map)['id']),
        contains(id),
      );
      final version = content['version'];
      expect(await ok('GET', '/v1/content?known=$version'), {
        'version': version,
      });
      await backend.content.refreshLibrary();
      expect(exercisesIn(Slot.biceps).map((e) => e.id), contains(id));

      await ok('POST', '$at/hidden', body: {'hidden': true});
      await backend.content.refreshLibrary();
      expect(exercisesIn(Slot.biceps).map((e) => e.id), isNot(contains(id)));
      expect(exerciseLibrary[id]!.name, 'Test curl');
      expect(
        (await call(
          'POST',
          '/v1/manage/exercises/tai-chi-flow/hidden',
          body: {'hidden': true},
        )).$1,
        409,
      );
    },
  );

  test('an interrupted upload goes on, and the video is published', () async {
    final id =
        (await ok(
              'POST',
              '/v1/manage/videos',
              body: {'name': 'squat.mov', 'bytes': clip.length},
            ))['id']!
            as String;
    final data = '/v1/manage/videos/$id/data';
    final third = clip.length ~/ 3;
    await ok('PUT', '$data?offset=0', bytes: clip.sublist(0, third));
    // The same part again, and one too far ahead, add nothing.
    for (final offset in [0, third * 2]) {
      final now = await ok(
        'PUT',
        '$data?offset=$offset',
        bytes: clip.sublist(offset, offset + 100),
      );
      expect(now['received'], third);
    }
    expect((await ok('GET', '/v1/manage/videos/$id'))['received'], third);
    await ok('PUT', '$data?offset=$third', bytes: clip.sublist(third));
    await backend.videos.idle;
    final video = await ok('GET', '/v1/manage/videos/$id');
    expect(video['status'], 'ready', reason: '${video['problem']}');

    const at = '/v1/manage/exercises/barbell-deadlift';
    await ok(
      'PUT',
      '$at/draft',
      body: changed('barbell-deadlift', {'video': id}),
    );
    expect((await call('POST', '$at/publish', body: {})).$1, 409);
    await ok(
      'PUT',
      '/v1/manage/videos/$id/credit',
      body: {'source': 'Filmed by us', 'license': 'Our own video'},
    );
    await ok('POST', '$at/publish', body: {});
    final listed =
        ((await ok('GET', '/v1/content'))['videos']! as List).single as Map;
    expect((listed['id'], listed['license']), (id, 'Our own video'));

    // No sign-in, in parts, and never outside its folder.
    final url = backend.url.resolve('/v1/media/$id.mp4');
    final whole = await http.get(url);
    expect(whole.bodyBytes.length, listed['bytes']);
    final part = await http.get(url, headers: {'range': 'bytes=4-7'});
    expect((part.statusCode, part.body), (206, 'ftyp'));
    expect(part.headers['content-range'], 'bytes 4-7/${listed['bytes']}');
    final beyond = await http.get(url, headers: {'range': 'bytes=99999999-'});
    expect(beyond.statusCode, 416);
    for (final bad in ['..%2F..%2Fpubspec.yaml', '$id.part', id]) {
      expect(
        (await http.get(backend.url.resolve('/v1/media/$bad'))).statusCode,
        404,
      );
    }
  });

  test('too much data is refused and leaves the upload usable', () async {
    final id = (await ok(
      'POST',
      '/v1/manage/videos',
      body: {'name': 'a.mp4', 'bytes': 100},
    ))['id'];
    final data = '/v1/manage/videos/$id/data';
    await ok('PUT', '$data?offset=0', bytes: List.filled(40, 1));
    final (status, _) = await call(
      'PUT',
      '$data?offset=40',
      bytes: List.filled(3 * 1024 * 1024, 1),
    );
    expect(status, 413);
    expect((await ok('GET', '/v1/manage/videos/$id'))['received'], 40);
    // Refused before anything is read.
    expect(
      (await call(
        'PUT',
        '$data?offset=40',
        as: null,
        bytes: List.filled(3 * 1024 * 1024, 1),
      )).$1,
      401,
    );
  });

  test('something that is not a video is refused', () async {
    // A playlist could make a careless server open other files.
    final bytes = utf8.encode(
      '#EXTM3U\n#EXTINF:1,\nfile:///etc/passwd\n#EXT-X-ENDLIST\n',
    );
    final id = (await ok(
      'POST',
      '/v1/manage/videos',
      body: {'name': 'x.mp4', 'bytes': bytes.length},
    ))['id'];
    await ok('PUT', '/v1/manage/videos/$id/data?offset=0', bytes: bytes);
    await backend.videos.idle;
    final video = await ok('GET', '/v1/manage/videos/$id');
    expect(video['status'], 'failed');
    expect(video['problem'], isNotEmpty);
    expect(
      (await call(
        'POST',
        '/v1/manage/videos',
        body: {'name': 'big', 'bytes': 600 * 1024 * 1024},
      )).$1,
      413,
    );
  });

  test('a recipe gets its nutrition here and waits for a dietitian', () async {
    final db = await backend.connect();
    await db.execute(
      'insert into food.foods (id, source, name, amounts) values '
      "(1, 'foundation', 'Oats', array[380, 13]::real[]), "
      "(2, 'foundation', 'Milk', array[60, 3.2]::real[])",
    );
    await db.close();
    const at = '/v1/manage/recipes/test-oats';
    final recipe = <String, Object?>{
      'id': 'test-oats',
      'name': 'Test oats',
      'slots': ['breakfast'],
      'ingredients': [
        {
          'name': 'Oats',
          'amount': 1,
          'unit': 'cup',
          'grams': 100,
          'aisle': 'grains',
          'food': 1,
        },
        {
          'name': 'Milk',
          'amount': 2,
          'unit': 'cups',
          'grams': 500,
          'aisle': 'dairy',
          'food': 9,
        },
      ],
      'steps': ['Cook it.'],
      'minutes': 10,
      'servings': 2,
      'vegetarian': true,
      'vegan': false,
      'halal': true,
      'allergens': null,
      'source': null,
      // Typed in by someone, so it must not count.
      'per_serving': {'calories': 1},
    };
    Future<List<Object?>> save() async {
      final saved = await ok('PUT', '$at/draft', body: {'data': recipe});
      return [for (final p in saved['problems']! as List) (p as Map)['field']];
    }

    expect(await save(), ['allergens']);
    recipe['allergens'] = ['milk'];
    expect(await save(), ['ingredients', 'check']);
    ((recipe['ingredients']! as List)[1] as Map)['food'] = 2;
    expect(await save(), ['check']);
    expect((await call('POST', '$at/publish', body: {})).$1, 409);
    await ok('POST', '$at/check', body: {'name': 'Dana Diet'});
    final done = await ok('POST', '$at/publish', body: {});
    expect((done['live']! as Map)['per_serving'], {
      'calories': 340,
      'protein': 14.5,
    });

    await backend.content.refreshLibrary();
    expect(recipeLibrary['test-oats']!.protein, 14.5);
    expect(openRecipes.map((r) => r.id), contains('test-oats'));
    await ok('POST', '$at/hidden', body: {'hidden': true});
    await backend.content.refreshLibrary();
    expect(openRecipes.map((r) => r.id), isNot(contains('test-oats')));
    expect(recipeLibrary, contains('test-oats'));
    // The two kinds do not mix.
    expect((await call('GET', '/v1/manage/exercises/test-oats')).$1, 404);
    expect((await call('GET', '/v1/manage/other/test-oats')).$1, 404);
  });

  test('its database role cannot read health data', () async {
    await expectLater(
      backend.pool.runTx((tx) async {
        await tx.execute('set local role fitness_content');
        await tx.execute('select * from app.measurements');
      }),
      throwsA(isA<ServerException>()),
    );
  });

  test(
    'the page is served, knows every choice and allows no outside code',
    () async {
      final page = await http.get(backend.url.resolve('/manage/'));
      expect(page.statusCode, 200);
      final policy = page.headers['content-security-policy']!;
      expect(policy, contains("script-src 'self';"));
      expect(policy, contains("connect-src 'self' http://auth.test;"));
      final script = (await http.get(backend.url.resolve('/manage/app.js')))
          .body;
      for (final word in [
        for (final k in TrainingKind.values) k.wire,
        for (final list in slotsOfKind.values)
          for (final s in list) s.name,
        for (final m in Muscle.values) m.name,
        for (final l in Load.values) l.name,
        for (final f in YogaFocus.values) f.name,
        ...bodyAreas,
        ...gearOptions,
        for (final s in MealSlot.values) s.wire,
        for (final a in Aisle.values) a.name,
        ...allergens.keys,
      ]) {
        expect(script, contains(RegExp('\\b$word: ')), reason: word);
      }
      expect(
        (await http.get(backend.url.resolve('/manage/secrets'))).statusCode,
        404,
      );
    },
  );

  test('uploads work without ffmpeg when the file is an MP4', () async {
    final plain = await TestBackend.start(
      migrations: 'migrations',
      ffmpeg: '/nowhere/ffmpeg',
    );
    addTearDown(plain.stop);
    final who = (email: contentOwner, role: ContentRole.owner);
    for (final (head, status) in [
      ('ftypisom', 'ready'),
      ('RIFFmore', 'failed'),
    ]) {
      final bytes = [0, 0, 0, 32, ...head.codeUnits, ...List.filled(50, 1)];
      final id = await plain.content.addVideo(who, 'a', bytes.length);
      await plain.videos.append(id, 0, Stream.value(bytes));
      await plain.videos.idle;
      expect((await plain.content.video(id))['status'], status);
    }
  });
}
