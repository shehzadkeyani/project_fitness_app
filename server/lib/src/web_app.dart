import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'http_helpers.dart';

/// Hands out the browser version of the app under `/app/`, from the same
/// address as the API.
class WebApp {
  WebApp(this.folder, {required this.authUrl});

  /// What `flutter build web` made.
  final Directory folder;

  /// Where people sign in, the only other address the page may talk to about
  /// them.
  final String authUrl;

  static const _types = {
    'html': 'text/html; charset=utf-8',
    'js': 'text/javascript; charset=utf-8',
    'css': 'text/css; charset=utf-8',
    'json': 'application/json',
    'wasm': 'application/wasm',
    'png': 'image/png',
    'webp': 'image/webp',
    'ttf': 'font/ttf',
    'otf': 'font/otf',
    'md': 'text/plain; charset=utf-8',
    'txt': 'text/plain; charset=utf-8',
  };

  late final _policy = [
    "default-src 'none'",
    "script-src 'self' 'wasm-unsafe-eval'",
    "worker-src 'self'",
    // Flutter sets styles from its code.
    "style-src 'self' 'unsafe-inline'",
    "img-src 'self' data: blob:",
    "media-src 'self' blob:",
    // Letters that our own font lacks, such as Arabic ones, come from Google.
    "font-src 'self' https://fonts.gstatic.com",
    "connect-src 'self' https://fonts.gstatic.com ${Uri.parse(authUrl).origin}",
    "frame-src 'self'",
    "manifest-src 'self'",
    "frame-ancestors 'none'",
    "base-uri 'self'",
    "form-action 'none'",
  ].join('; ');

  void addRoutes(Router router) {
    router
      ..get('/app', (Request _) => Response.movedPermanently('/app/'))
      ..get('/app/files.json', _files)
      ..get('/app/<path|.*>', _file);
  }

  File _at(String path) => File.fromUri(folder.uri.resolve(path));

  Future<Response> _file(Request request, String path) async {
    final name = path.isEmpty ? 'index.html' : Uri.decodeComponent(path);
    // Names that could lead out of the folder, also on Windows, are not ours.
    final plain =
        RegExp(r'^[A-Za-z0-9_\-./]+$').hasMatch(name) &&
        !name.split('/').any((part) => part.isEmpty || part.startsWith('.'));
    final file = plain ? _at(name) : null;
    if (file == null || !await file.exists()) {
      if (name != 'index.html') return Response.notFound('Not found');
      return Response.notFound(
        'The browser version has not been built here yet. See app/README.md.',
      );
    }
    final about = await file.stat();
    final tag = _tag(about);
    final headers = {
      'etag': tag,
      // Kept, but always asked about first, so an update arrives at once.
      'cache-control': 'no-cache',
      'x-content-type-options': 'nosniff',
      'referrer-policy': 'no-referrer',
      'content-security-policy': _policy,
      'permissions-policy': 'camera=(self), microphone=(), geolocation=()',
    };
    // Compressing on the way out marks the tag as weak.
    final known = request.headers['if-none-match'] ?? '';
    if (known.split(',').any((t) => t.trim().replaceFirst('W/', '') == tag)) {
      return Response.notModified(headers: headers);
    }
    return Response.ok(
      file.openRead(),
      headers: {
        ...headers,
        'content-type':
            _types[name.split('.').last] ?? 'application/octet-stream',
      },
    );
  }

  static String _tag(FileStat about) =>
      '"${about.size.toRadixString(36)}-${about.modified.millisecondsSinceEpoch.toRadixString(36)}"';

  /// What the page keeps in the browser to open without a connection. The
  /// rest it has already loaded by then.
  Future<Response> _files(Request request) async {
    final program = _at('main.dart.js');
    if (!await program.exists()) return Response.notFound('Not found');
    final root = folder.absolute.uri.path;
    return jsonResponse(200, {
      'version': _tag(await program.stat()),
      'files': [
        'drift_worker.js',
        'sqlite3.wasm',
        await for (final f in Directory.fromUri(
          folder.uri.resolve('assets/'),
        ).list(recursive: true))
          if (f is File) f.absolute.uri.path.substring(root.length),
      ],
    });
  }
}
