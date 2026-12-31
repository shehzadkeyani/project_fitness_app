import 'dart:convert';
import 'dart:io';

import 'package:fitness_server/testing.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

void main() {
  late TestBackend backend;
  late Directory folder;

  setUpAll(() async {
    final outer = Directory.systemTemp.createTempSync('fitness_web');
    folder = Directory('${outer.path}/web')..createSync();
    File('${outer.path}/secret.js').writeAsStringSync('secret');
    backend = await TestBackend.start(migrations: 'migrations', webApp: folder);
  });

  tearDownAll(() async {
    await backend.stop();
    folder.parent.deleteSync(recursive: true);
  });

  Future<http.Response> get(String path, {String? tag}) => http.get(
    Uri.parse('${backend.url}$path'),
    headers: {'if-none-match': ?tag},
  );

  test('says when the browser version was not built', () async {
    final page = await get('/app/');
    expect(page.statusCode, 404);
    expect(page.body, contains('not been built'));
    expect((await get('/app/files.json')).statusCode, 404);
  });

  test('hands out the app and only the app', () async {
    File('${folder.path}/index.html').writeAsStringSync('<p>app</p>');
    File('${folder.path}/main.dart.js').writeAsStringSync('start()');
    File('${folder.path}/assets/exercises/squat-1.webp')
      ..createSync(recursive: true)
      ..writeAsBytesSync([1, 2]);

    final page = await get('/app');
    expect(page.body, '<p>app</p>');
    expect(page.headers['content-type'], startsWith('text/html'));
    expect(
      page.headers['content-security-policy'],
      allOf(contains('http://auth.test;'), contains("frame-ancestors 'none'")),
    );

    final code = await get('/app/main.dart.js');
    expect(code.headers['content-type'], startsWith('text/javascript'));
    final tag = code.headers['etag']!;
    expect((await get('/app/main.dart.js', tag: 'W/$tag')).statusCode, 304);
    File('${folder.path}/main.dart.js').writeAsStringSync('startAgain()');
    expect((await get('/app/main.dart.js', tag: tag)).statusCode, 200);

    final list = jsonDecode((await get('/app/files.json')).body) as Map;
    expect(list['files'], contains('assets/exercises/squat-1.webp'));

    for (final path in [
      '..%2Fsecret.js',
      '..%5Csecret.js',
      '%2E%2E/secret.js',
      'C:%5Csecret.js',
      '%2Fetc/passwd',
      'assets',
      'nothing.js',
    ]) {
      final answer = await get('/app/$path');
      expect(answer.statusCode, 404, reason: path);
      expect(answer.body, isNot(contains('secret')));
    }
  });
}
