import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import '../reminders/notifier.dart';
import '../reminders/reminders.dart';

/// Browsers only keep secrets for https addresses and for this computer.
bool get isSafeAddress => web.window.isSecureContext;

const _name = 'fit-persona-tab';
final _tabs = web.BroadcastChannel(_name);
Completer<void>? _working;

/// Makes this the one tab that works with the data, and returns when it is.
/// Any other tab is told to stop, and [onLost] runs when that happens here.
Future<void> takeOver(Future<void> Function() onLost) async {
  if (_working != null) return;
  final working = _working = Completer<void>();
  final ours = Completer<void>();
  var left = false;

  Future<void> leave() async {
    if (left) return;
    left = true;
    _tabs.onmessage = null;
    try {
      await onLost();
    } finally {
      _working = null;
      if (!working.isCompleted) working.complete();
    }
  }

  // The lock is ours until this ends.
  JSPromise<JSAny?> hold(web.Lock? _) {
    _tabs.onmessage = ((web.MessageEvent _) => unawaited(leave())).toJS;
    ours.complete();
    return working.future.toJS;
  }

  Future<void> ask(web.LockOptions options) =>
      web.window.navigator.locks.request(_name, options, hold.toJS).toDart;

  _tabs.postMessage('leave'.toJS);
  // A tab that the browser has put to sleep does not answer.
  final patience = web.AbortSignal.timeout(2000);
  unawaited(
    ask(web.LockOptions(signal: patience))
        .catchError((_) => ask(web.LockOptions(steal: true)))
        // Taken from us while asleep.
        .catchError((_) => leave()),
  );
  await ours.future;
}

Notifier tabNotifier() => _TabNotifier();

/// Browsers cannot plan a notification ahead, so these show only while the app
/// is open in a tab.
class _TabNotifier implements Notifier {
  final _timers = <Timer>[];

  @override
  Future<bool> allow() async {
    if (web.Notification.permission == 'granted') return true;
    final answer = await web.Notification.requestPermission().toDart;
    return answer.toDart == 'granted';
  }

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
    final now = DateTime.now();
    for (final r in reminders) {
      _timers.add(Timer(r.at.difference(now), () => unawaited(_show(r))));
    }
  }

  Future<void> _show(Reminder reminder) async {
    // A computer that slept through the time would show it at any hour.
    final late = DateTime.now().difference(reminder.at);
    if (late > const Duration(minutes: 30)) return;
    try {
      final worker = await web.window.navigator.serviceWorker.ready.toDart;
      await worker
          .showNotification(
            reminder.kind.title,
            web.NotificationOptions(
              body: reminder.kind.body,
              tag: reminder.kind.name,
              icon: 'icons/192.png',
            ),
          )
          .toDart;
    } catch (_) {
      // Notifications were turned off in the browser meanwhile.
    }
  }
}

web.HTMLIFrameElement? _frame;

/// Shows another page of our own server.
class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.page});
  final Uri page;

  @override
  Widget build(BuildContext context) => HtmlElementView.fromTagName(
    tagName: 'iframe',
    onElementCreated: (element) {
      _frame = (element as web.HTMLIFrameElement)
        ..src = '$page'
        ..title = 'Video'
        ..allow = 'autoplay; encrypted-media; fullscreen; picture-in-picture'
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%';
    },
  );
}

/// Pauses the video in [PageFrame]. Both players listen for messages like
/// these.
void pausePlayer() {
  final player = _frame?.contentDocument?.querySelector('iframe');
  final window = (player as web.HTMLIFrameElement?)?.contentWindow;
  window
    ?..postMessage(
      '{"event":"command","func":"pauseVideo","args":[]}'.toJS,
      '*'.toJS,
    )
    ..postMessage({'x-tiktok-player': true, 'type': 'pause'}.jsify(), '*'.toJS);
}
