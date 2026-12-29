import 'dart:convert';

import 'package:fitness_core/fitness_core.dart';
import 'package:http/http.dart' as http;
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'api_error.dart';

/// Looks at a video address that someone pasted in the content manager. Only
/// ever contacts YouTube and TikTok, whatever the address says.
class WebVideoFinder {
  WebVideoFinder({http.Client? client}) : _http = client ?? http.Client();

  final http.Client _http;
  static const _patience = Duration(seconds: 8);

  Future<Map<String, Object?>> find(String address) async {
    var video = WebVideo.parse(address);
    if (video == null) {
      throw const ApiError(
        400,
        'invalid_request',
        'Paste a full web address that starts with https',
      );
    }
    String? problem;
    if (_isShort(video)) {
      final full = await _follow(video.url);
      if (full == null) {
        problem =
            'This short TikTok link could not be followed. Open it in a '
            'browser and copy the full address to play it inside the app.';
      } else {
        video = full;
      }
    }

    Map<String, Object?>? about;
    var canEmbed = video.canEmbed;
    if (video.canEmbed) {
      final (status, answer) = await _ask(video);
      about = answer;
      switch (status) {
        // TikTok answers this way for videos that do not exist, too.
        case 200 when '${answer?['title'] ?? ''}'.trim().isEmpty:
          problem =
              '${video.place} gave no details about this video, so it may be '
              'private or removed. Check that it plays below.';
        case 200:
          break;
        case 401 || 403 when video.site == VideoSite.youtube:
          canEmbed = false;
          problem =
              'The owner does not let other apps play this video. It can '
              'still open as a link.';
        case 400 || 404:
          canEmbed = false;
          problem = 'This video was not found. It may be private or removed.';
        default:
          problem =
              '${video.place} could not be asked about this video. Check that '
              'it plays below.';
      }
    }
    String? words(String key) => switch (about?[key]) {
      final String s when s.trim().isNotEmpty =>
        s.length > 200 ? s.substring(0, 200) : s,
      _ => null,
    };
    return {
      'url': video.url,
      'place': video.place,
      'can_embed': canEmbed,
      'player': canEmbed ? video.playerPath : null,
      'title': words('title'),
      'author': words('author_name'),
      'problem': problem,
    };
  }

  static bool _isShort(WebVideo video) {
    final uri = Uri.parse(video.url);
    return const {'vm.tiktok.com', 'vt.tiktok.com'}.contains(uri.host) ||
        _isTikTok(uri) && uri.pathSegments.firstOrNull == 't';
  }

  static bool _isTikTok(Uri uri) =>
      uri.isScheme('https') &&
      (uri.host == 'tiktok.com' || uri.host.endsWith('.tiktok.com'));

  /// The video behind a short link, or null.
  Future<WebVideo?> _follow(String address) async {
    var at = Uri.parse(address);
    try {
      for (var hop = 0; hop < 5; hop++) {
        final request = http.Request('GET', at)..followRedirects = false;
        final response = await _http.send(request).timeout(_patience);
        // The page itself is not needed.
        await response.stream.listen(null).cancel();
        final next = response.headers['location'];
        if (next == null) return null;
        at = at.resolve(next);
        if (!_isTikTok(at)) return null;
        final video = WebVideo.parse(at.toString());
        if (video != null && video.canEmbed) return video;
      }
    } catch (_) {
      // Not reachable.
    }
    return null;
  }

  /// Asks the site what the video is, and whether others may play it.
  Future<(int, Map<String, Object?>?)> _ask(WebVideo video) async {
    final service = switch (video.site!) {
      VideoSite.youtube => Uri.https('www.youtube.com', '/oembed', {
        'url': 'https://www.youtube.com/watch?v=${video.id}',
        'format': 'json',
      }),
      VideoSite.tiktok => Uri.https('www.tiktok.com', '/oembed', {
        'url': video.url,
      }),
    };
    try {
      final response = await _http.get(service).timeout(_patience);
      if (response.statusCode != 200) return (response.statusCode, null);
      final answer = jsonDecode(utf8.decode(response.bodyBytes));
      return (200, answer is Map<String, Object?> ? answer : null);
    } catch (_) {
      return (0, null);
    }
  }
}

/// The official player of YouTube or TikTok on a page of our own, for the app
/// and for the preview in the content manager. It has to be a real page,
/// because YouTube refuses to play when it cannot see where it is shown.
Response watchPage(Request request) {
  final site = VideoSite.values.asNameMap()[request.params['site']];
  final id = request.params['id']!;
  // Reading it as an address checks the id too.
  final video = switch (site) {
    VideoSite.youtube => WebVideo.parse('https://www.youtube.com/watch?v=$id'),
    VideoSite.tiktok => WebVideo.parse('https://www.tiktok.com/@/video/$id'),
    null => null,
  };
  if (video == null || video.site != site || video.id != id) {
    throw const ApiError(404, 'not_found', 'There is no such video');
  }
  final asked = request.url.queryParameters;
  final start = int.tryParse(asked['start'] ?? '');
  final play = asked['play'] == '1' ? '1' : '0';
  final player = switch (site!) {
    VideoSite.youtube => Uri.https('www.youtube-nocookie.com', '/embed/$id', {
      'playsinline': '1',
      'rel': '0',
      'enablejsapi': '1',
      'autoplay': play,
      if (start != null && start > 0) 'start': '$start',
    }),
    VideoSite.tiktok => Uri.https('www.tiktok.com', '/player/v1/$id', {
      'rel': '0',
      'description': '1',
      'music_info': '1',
      'autoplay': play,
    }),
  };
  final source = const HtmlEscape(HtmlEscapeMode.attribute).convert('$player');
  return Response.ok(
    '''
<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex"><title>${site.label} video</title>
<style>html,body{margin:0;height:100%;background:#000}iframe{display:block;border:0;width:100%;height:100%}</style>
</head><body><iframe src="$source" title="${site.label} video"
allow="autoplay; encrypted-media; fullscreen; picture-in-picture"
referrerpolicy="strict-origin-when-cross-origin"></iframe></body></html>
''',
    headers: {
      'content-type': 'text/html; charset=utf-8',
      'x-content-type-options': 'nosniff',
      'referrer-policy': 'strict-origin-when-cross-origin',
      'content-security-policy':
          "default-src 'none'; style-src 'unsafe-inline'; "
          'frame-src https://www.youtube-nocookie.com https://www.tiktok.com; '
          "frame-ancestors 'self'; base-uri 'none'; form-action 'none'",
    },
  );
}
