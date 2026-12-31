import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../browser/browser.dart';
import '../config.dart';
import '../reminders/reminder_keeper.dart';
import '../sync/sync_engine.dart';
import 'account_data.dart';
import 'consent.dart';
import 'home.dart';
import 'setup.dart';
import 'sign_in.dart';
import 'theme.dart';
import 'widgets.dart';

class FitnessApp extends StatefulWidget {
  const FitnessApp({
    super.key,
    required this.app,
    this.configured = true,
    this.watchConnection = true,
  });
  final AppState app;
  final bool configured;
  final bool watchConnection;
  @override
  State<FitnessApp> createState() => _FitnessAppState();
}

class _FitnessAppState extends State<FitnessApp> {
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<void>? _connection;

  /// A new one for each account. Pages left open by the previous one go away
  /// at once, because they cannot be drawn without it.
  var _navigator = GlobalKey<NavigatorState>();
  Account? _account;
  AccountData? _data;
  ReminderKeeper? _reminders;

  /// Notices midnight and a changed clock while the app stays open.
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _data?.checkClock();
        _sync();
      },
    );
    _watchClock();
    if (widget.watchConnection) {
      // Only a hint to try sooner. Sync also retries by itself.
      _connection = Connectivity().onConnectivityChanged.listen(
        (_) => _sync(),
        onError: (_) {},
      );
    }
    widget.app.addListener(_accountChanged);
    _accountChanged();
  }

  void _watchClock() {
    final now = widget.app.now();
    final soon = Duration(
      seconds: 60 - now.second,
      milliseconds: -now.millisecond,
    );
    _clock = Timer(soon, () {
      // A new day can need a new week's plan.
      if (_data?.checkClock() ?? false) _sync();
      _watchClock();
    });
  }

  void _sync() => unawaited(widget.app.account?.sync.syncNow());

  void _accountChanged() {
    if (widget.app.account == _account) return;
    final old = _data;
    _reminders?.stop();
    setState(() {
      _account = widget.app.account;
      _navigator = GlobalKey<NavigatorState>();
      _data = _account == null ? null : AccountData(_account!);
      _reminders = switch ((_data, widget.app.notifier)) {
        (final data?, final notifier?) => ReminderKeeper(data, notifier),
        _ => null,
      };
    });
    if (old != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    _lifecycle.dispose();
    unawaited(_connection?.cancel());
    widget.app.removeListener(_accountChanged);
    _reminders?.stop();
    _data?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: appName,
    debugShowCheckedModeBanner: false,
    navigatorKey: _navigator,
    theme: appTheme(Brightness.light),
    darkTheme: appTheme(Brightness.dark),
    // Above the navigator, so pushed pages can read the account too.
    builder: (context, child) => _data == null
        ? child!
        : AccountScope(
            key: ObjectKey(_data),
            app: widget.app,
            data: _data!,
            child: child!,
          ),
    home: ListenableBuilder(
      listenable: widget.app,
      builder: (context, _) => _first(),
    ),
  );

  Widget _first() {
    if (!widget.configured) {
      return const _Message(
        title: 'This build has no server address',
        text: 'Build the app again with API_URL and AUTH_URL set. See app/README.md.',
      );
    }
    if (kIsWeb && !isSafeAddress) {
      return const _Message(
        title: 'This address is not secure',
        text: 'Your health data needs an address that begins with https, or with http://localhost on this computer.',
      );
    }
    if (widget.app.elsewhere) {
      return _Message(
        title: '$appName is open in another tab',
        text: 'Your changes are saved. Only one tab can be used at a time.',
        action: 'Use it here',
        onAction: widget.app.start,
      );
    }
    if (widget.app.loading) return const _Loading();
    if (widget.app.startupError != null) {
      return _Message(
        title: 'We could not open your data',
        text: 'Unlock your device, then try again. If this keeps happening, restart the device.',
        action: 'Try again',
        onAction: widget.app.start,
      );
    }
    return _data == null ? SignInScreen(app: widget.app) : const _SignedIn();
  }
}

/// Decides what a signed-in person sees first.
class _SignedIn extends StatefulWidget {
  const _SignedIn();
  @override
  State<_SignedIn> createState() => _SignedInState();
}

class _SignedInState extends State<_SignedIn> {
  bool _settingUp = false;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    if (!data.isReady) return const _Loading();
    // On a new device, wait for the account before asking for anything twice.
    if (data.profile == null && !data.hasSynced) {
      if (data.sync.phase.value == SyncPhase.syncing) {
        return const _Loading(text: 'Getting your account ready');
      }
      return _Message(
        title: 'We need a connection once',
        text: 'Connect to the internet to finish signing in. After that the app works offline.',
        action: 'Try again',
        onAction: data.sync.syncNow,
      );
    }
    if (!data.hasAgreed) return const ConsentScreen();
    if (data.profile == null) _settingUp = true;
    if (_settingUp) {
      return SetupFlow(onDone: () => setState(() => _settingUp = false));
    }
    return const HomeShell();
  }
}

class _Loading extends StatelessWidget {
  const _Loading({this.text});
  final String? text;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          const CircularProgressIndicator(),
          if (text != null) Text(text!),
        ],
      ),
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message({
    required this.title,
    required this.text,
    this.action,
    this.onAction,
  });
  final String title;
  final String text;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: PageBody(
      maxWidth: 440,
      children: [
        const SizedBox(height: 80),
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        Text(text),
        if (action != null)
          FilledButton(onPressed: onAction, child: Text(action!)),
      ],
    ),
  );
}
