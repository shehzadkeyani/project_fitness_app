/// Sites whose official player can play a video inside the app.
enum VideoSite {
  youtube('YouTube'),
  tiktok('TikTok');

  const VideoSite(this.label);
  final String label;
}

final _youtubeId = RegExp(r'^[A-Za-z0-9_-]{11}$');
final _tiktokId = RegExp(r'^[0-9]{5,25}$');
final _hostName = RegExp(r'^([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z]{2,}$');

/// A video on another website. It needs a connection, and nothing of it is
/// kept on the device.
class WebVideo {
  const WebVideo._(
    this.url, {
    this.embed = false,
    this.site,
    this.id,
    this.start,
    this.tall = false,
  });

  /// Reads an address someone copied from a website or an app. Null when it is
  /// not a safe web address. The tracking parts that sites add are left out.
  static WebVideo? parse(String text) {
    var address = text.trim();
    if (address.isEmpty || address.length > 500) return null;
    if (!address.contains('://')) address = 'https://$address';
    final uri = Uri.tryParse(address);
    if (uri == null ||
        !uri.isScheme('https') ||
        uri.userInfo.isNotEmpty ||
        uri.hasPort && uri.port != 443 ||
        !_hostName.hasMatch(uri.host)) {
      return null;
    }
    final Map<String, String> asked;
    final List<String> path;
    try {
      asked = uri.queryParameters;
      path = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    } on FormatException {
      return null;
    }
    final host = uri.host.replaceFirst(RegExp(r'^(www|m|music)\.'), '');
    switch (host) {
      case 'youtu.be' || 'youtube.com' || 'youtube-nocookie.com':
        final tall = path.length == 2 && path.first == 'shorts';
        final id = switch (path) {
          [final id] when host == 'youtu.be' => id,
          ['watch'] => asked['v'],
          ['shorts' || 'embed' || 'live' || 'v', final id] => id,
          _ => null,
        };
        if (id == null || !_youtubeId.hasMatch(id)) break;
        final start = _seconds(asked['t'] ?? asked['start']);
        return WebVideo._(
          tall
              ? 'https://www.youtube.com/shorts/$id'
              : 'https://www.youtube.com/watch?v=$id'
                    '${start == null ? '' : '&t=${start}s'}',
          site: VideoSite.youtube,
          id: id,
          start: tall ? null : start,
          tall: tall,
        );
      case 'tiktok.com':
        final id = switch (path) {
          [final who, 'video', final id] when who.startsWith('@') => id,
          _ => null,
        };
        if (id == null || !_tiktokId.hasMatch(id)) break;
        return WebVideo._(
          'https://www.tiktok.com/${path.first}/video/$id',
          site: VideoSite.tiktok,
          id: id,
          tall: true,
        );
    }
    return WebVideo._(uri.toString());
  }

  final String url;

  /// Whether it plays inside the app. Otherwise it opens in the browser, or
  /// in the app of that site.
  final bool embed;

  /// The site and the video there, when we can play it inside the app.
  final VideoSite? site;
  final String? id;

  /// Seconds to skip at the beginning.
  final int? start;

  /// Filmed upright.
  final bool tall;

  bool get canEmbed => site != null;

  WebVideo embedded(bool embed) => WebVideo._(
    url,
    embed: embed && canEmbed,
    site: site,
    id: id,
    start: start,
    tall: tall,
  );

  /// Where people find it, in words.
  String get place =>
      site?.label ?? Uri.parse(url).host.replaceFirst('www.', '');

  /// The page on our server that holds the official player. YouTube only plays
  /// for a page that says where it is, which a page inside the app cannot.
  String? get playerPath => site == null
      ? null
      : '/watch/${site!.name}/$id${start == null ? '' : '?start=$start'}';

  Map<String, Object?> toJson() => {'url': url, 'embed': embed};

  /// "90", "90s" or "1m30s".
  static int? _seconds(String? text) {
    final m = RegExp(r'^(?:(\d{1,2})h)?(?:(\d{1,3})m)?(?:(\d{1,5})s?)?$')
        .firstMatch(text ?? '');
    if (m == null) return null;
    int part(int n) => int.parse(m[n] ?? '0');
    final all = part(1) * 3600 + part(2) * 60 + part(3);
    return all == 0 ? null : all;
  }
}
