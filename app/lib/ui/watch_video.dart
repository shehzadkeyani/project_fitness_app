import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../browser/browser.dart';
import 'account_data.dart';
import 'plan.dart';
import 'widgets.dart';

/// Opens the video of [exercise] on another website, inside the app or
/// outside it. Nothing is asked from that website before the tap. Hidden when
/// there is no such video.
class WatchButton extends StatelessWidget {
  const WatchButton({super.key, required this.exercise, this.around});
  final Exercise? exercise;

  /// Runs what it is given while the video is open.
  final Future<void> Function(Future<void> Function() watch)? around;

  @override
  Widget build(BuildContext context) {
    final exercise = this.exercise;
    final video = exercise?.webVideo;
    if (exercise == null || video == null) return const SizedBox.shrink();
    final inside = video.embed && (kIsWeb || WebViewPlatform.instance != null);

    Future<void> open() => inside
        ? Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => WatchScreen(exercise: exercise, video: video),
            ),
          )
        : openLink(context, Uri.parse(video.url));

    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          FilledButton.tonalIcon(
            icon: Icon(inside ? Icons.play_circle_outline : Icons.open_in_new),
            label: const Text('Watch video'),
            onPressed: () => around == null ? open() : around!(open),
          ),
          Text(
            inside
                ? 'Plays from ${video.place}. Needs internet.'
                : 'Opens ${video.place}. Needs internet.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Opens [url] in the browser, or in the app that belongs to it.
Future<void> openLink(BuildContext context, Uri url) async {
  var opened = false;
  try {
    opened = await launchUrl(url, mode: LaunchMode.externalApplication);
  } catch (_) {
    // Nothing on this device opens it.
  }
  if (!opened && context.mounted) {
    showNotice(context, 'Open $url in your browser.');
  }
}

/// Whether the player may go to [url] itself. Everything else it asks for,
/// such as the channel of the video, opens outside the app.
bool staysInPlayer(
  String url, {
  required Uri page,
  required bool mainFrame,
  required TargetPlatform platform,
}) {
  if (url == '$page' || url == 'about:blank') return true;
  // Windows only asks about the page itself and about new windows, and it
  // says that those are not the main frame.
  return !mainFrame && platform != TargetPlatform.windows;
}

/// The official player of the website, with the instructions below it.
class WatchScreen extends StatefulWidget {
  const WatchScreen({super.key, required this.exercise, required this.video});
  final Exercise exercise;
  final WebVideo video;

  @override
  State<WatchScreen> createState() => _WatchScreenState();
}

class _WatchScreenState extends State<WatchScreen> {
  WebViewController? _web;
  Uri? _page;
  late final AppLifecycleListener _life;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    // A video must not go on playing when nobody can see it.
    _life = AppLifecycleListener(onHide: _pause);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_page != null) return;
    final player = AccountScope.appOf(context)
        .page(widget.video.playerPath!.substring(1));
    final page = _page = player.replace(
      queryParameters: {...player.queryParameters, 'play': '1'},
    );
    if (!kIsWeb) unawaited(_open(_web = _controller(), page));
  }

  static WebViewController _controller() {
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      return WebViewController.fromPlatformCreationParams(
        WebKitWebViewControllerCreationParams(
          allowsInlineMediaPlayback: true,
          mediaTypesRequiringUserAction: const {},
        ),
      );
    }
    final web = WebViewController();
    if (web.platform case final AndroidWebViewController android) {
      unawaited(android.setMediaPlaybackRequiresUserGesture(false));
    }
    return web;
  }

  Future<void> _open(WebViewController web, Uri page) async {
    try {
      await web.setJavaScriptMode(JavaScriptMode.unrestricted);
      await web.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (staysInPlayer(
              request.url,
              page: page,
              mainFrame: request.isMainFrame,
              platform: defaultTargetPlatform,
            )) {
              return NavigationDecision.navigate;
            }
            final url = Uri.tryParse(request.url);
            if (url != null && url.isScheme('https') && mounted) {
              unawaited(openLink(context, url));
            }
            return NavigationDecision.prevent;
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame ?? true) _fail();
          },
          onHttpError: (error) {
            if (error.request?.uri == page) _fail();
          },
        ),
      );
      await web.loadRequest(page);
    } catch (_) {
      _fail();
    }
  }

  void _fail() {
    if (mounted) setState(() => _failed = true);
  }

  void _retry() {
    setState(() => _failed = false);
    unawaited(_web!.loadRequest(_page!).catchError((_) => _fail()));
  }

  /// Both players listen for messages like these.
  void _pause() {
    if (kIsWeb) return pausePlayer();
    unawaited(
      _web
          ?.runJavaScript('''
const player = document.querySelector('iframe').contentWindow;
player.postMessage('{"event":"command","func":"pauseVideo","args":[]}', '*');
player.postMessage({'x-tiktok-player': true, type: 'pause'}, '*');
''')
          .catchError((_) {}),
    );
  }

  @override
  void dispose() {
    _life.dispose();
    // Some platforms keep the page, with its sound, for a while.
    unawaited(_web?.loadRequest(Uri.parse('about:blank')).catchError((_) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final player = _failed
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                const Text('The video did not load. Check your connection.'),
                TextButton(onPressed: _retry, child: const Text('Try again')),
              ],
            ),
          )
        : kIsWeb
        ? PageFrame(page: _page!)
        : WebViewWidget(controller: _web!);
    final more = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          icon: const Icon(Icons.open_in_new),
          label: Text('Open in ${video.place}'),
          onPressed: () {
            _pause();
            unawaited(openLink(context, Uri.parse(video.url)));
          },
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(widget.exercise.name)),
      body: SafeArea(
        top: false,
        child: video.tall
            ? Column(
                children: [
                  Expanded(child: player),
                  more,
                ],
              )
            : LayoutBuilder(
                builder: (context, space) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      // YouTube asks for at least 200 by 200.
                      height: (space.maxWidth * 9 / 16).clamp(
                        200,
                        space.maxHeight * 0.65 < 200
                            ? 200
                            : space.maxHeight * 0.65,
                      ),
                      child: player,
                    ),
                    more,
                    Expanded(
                      child: PageBody(
                        children: [Cues(exercise: widget.exercise)],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
