import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fitness_app/app_state.dart';
import 'package:fitness_app/config.dart';
import 'package:fitness_app/sync/sync_engine.dart';
import 'package:fitness_app/ui/app.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_test.dart' show MemorySecrets;

/// Goes through the app as a person would, with a stand-in server.
void main() {
  final user = newId();
  final now = DateTime(2026, 12, 28, 9);
  late Directory folder;
  late AppState app;
  late List<Map<String, Object?>> pushed;
  var online = true;

  http.Response json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );

  Future<http.Response> server(http.Request request) async {
    if (!online) throw const SocketException('offline');
    switch (request.url.path) {
      case '/auth/verify':
        if (!request.body.contains('123456')) return json({}, 403);
        return json({
          'access_token': 'a',
          'refresh_token': 'r',
          'expires_in': 3600,
          'user': {'id': user, 'email': 'sam@example.com'},
        });
      case '/v1/sync/push':
        final changes = ((jsonDecode(request.body) as Map)['changes'] as List)
            .cast<Map<String, Object?>>();
        pushed.addAll(changes);
        return json({
          'rev': 9,
          'applied': [for (final c in changes) c['change_id']],
          'rejected': <Object>[],
        });
      case '/v1/sync/pull':
        return json({
          'records': <Object>[],
          'next_since': 9,
          'more': false,
          'reset': false,
        });
      default:
        return json({});
    }
  }

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() {
    online = true;
    pushed = [];
    folder = Directory.systemTemp.createTempSync('fitness');
    app = AppState(
      config: const AppConfig(
        apiUrl: 'http://api.test',
        authUrl: 'http://api.test/auth',
        authKey: '',
      ),
      secrets: MemorySecrets(),
      folder: () async => folder,
      client: MockClient(server),
      openDatabase: (_, _) => NativeDatabase.memory(),
      now: () => now,
    );
  });
  tearDown(() => folder.deleteSync(recursive: true));

  /// Lets real file, database and timer work finish, then redraws.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 25; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 4)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // Typing also scrolls, so let that finish before and after moving there.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.ensureVisible(finder);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> signIn(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(FitnessApp(app: app, watchConnection: false));
    await tester.runAsync(app.start);
    await settle(tester);
    await tester.enterText(find.byKey(const Key('email')), 'Sam@Example.com');
    await tap(tester, find.text('Email me a code'));
    await tester.enterText(find.byKey(const Key('code')), '123456');
    await tap(tester, find.text('Sign in'));
  }

  Future<void> agree(WidgetTester tester) async {
    await tap(tester, find.byKey(const Key('agree-health')));
    await tap(tester, find.byKey(const Key('agree-terms')));
    await tap(tester, find.text('Continue'));
  }

  Future<void> basics(WidgetTester tester, {String year = '1990'}) async {
    await tester.enterText(find.byKey(const Key('name')), 'Sam Lee');
    await tap(tester, find.byKey(const Key('birth-month')));
    await tap(tester, find.text('April').last);
    await tester.enterText(find.byKey(const Key('birth-year')), year);
    await tap(tester, find.text('Male'));
    await tester.enterText(find.byKey(const Key('feet')), '5');
    await tester.enterText(find.byKey(const Key('inches')), '10');
    await tester.enterText(find.byKey(const Key('weight')), '192');
    await tap(tester, find.text('Continue'));
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.runAsync(app.signOut);
    await settle(tester);
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  }

  testWidgets('sign in, set up, log offline, and sync again', (tester) async {
    await signIn(tester);
    expect(find.text('Before you start'), findsOneWidget);
    expect(pushed, isEmpty);
    await agree(tester);

    await basics(tester);
    await tap(tester, find.text('Mostly sitting'));
    await tap(tester, find.text('Gym'));
    await tap(tester, find.text('Yoga'));
    await tap(tester, find.text('Continue'));

    await tap(tester, find.text('Lose fat'));
    await tap(tester, find.text('Weight'));
    expect(find.text('Now: 192 lb'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('target')), '175');
    await tap(tester, find.text('Save target'));
    expect(find.text('192 lb to 175 lb'), findsOneWidget);

    // One the app does not suggest first, going up, with no reading yet.
    expect(find.text('Shoulders'), findsNothing);
    await tap(tester, find.text('More measurements'));
    await tap(tester, find.text('Shoulders'));
    await tester.enterText(find.byKey(const Key('start')), '44');
    await tap(tester, find.text('Increase'));
    expect(find.textContaining('do not promise a date'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('change')), '2');
    await tap(tester, find.text('Save target'));
    expect(find.text('44 in to 46 in'), findsOneWidget);
    await tap(tester, find.text('Continue'));

    await tester.enterText(find.byKey(const Key('measure-belly')), '38.5');
    await tester.enterText(find.byKey(const Key('measure-neck')), '15');
    await tap(tester, find.text('Finish'));
    expect(find.text('Hello, Sam'), findsOneWidget);
    expect(find.textContaining('192 lb now, from 192 lb'), findsOneWidget);
    expect(find.textContaining('44 in now, from 44 in'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNWidgets(2));

    await tester.runAsync(app.account!.sync.syncNow);
    await settle(tester);
    final tables = pushed.map((c) => c['table']).toSet();
    expect(tables, {
      'consents',
      'profiles',
      'goals',
      'measurements',
      'targets',
    });
    final profile =
        pushed.lastWhere((c) => c['table'] == 'profiles')['data']! as Map;
    expect(profile['height_cm'], 177.8);
    expect(profile['styles'], ['gym', 'yoga']);
    expect(profile['daily_activity'], 'sitting');

    // Turning a target around and removing one.
    await tap(tester, find.text('Progress'));
    await tap(tester, find.text('Lose fat'));
    await tap(tester, find.text('44 in to 46 in'));
    await tap(tester, find.text('Reduce'));
    await tap(tester, find.text('Save target'));
    expect(find.text('44 in to 42 in'), findsOneWidget);
    await tap(tester, find.text('44 in to 42 in'));
    await tap(tester, find.text('Remove target'));
    expect(find.text('44 in to 42 in'), findsNothing);
    await tap(tester, find.text('Save'));
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tester.runAsync(app.account!.sync.syncNow);
    await settle(tester);

    online = false;
    expect(find.text('Body fat (estimate)'), findsOneWidget);
    await tap(tester, find.widgetWithText(ListTile, '192 lb'));
    await tester.enterText(find.byKey(const Key('edit-value')), '190.5');
    await tap(tester, find.text('Save'));
    expect(find.widgetWithText(ListTile, '190.5 lb'), findsOneWidget);
    await tester.runAsync(app.account!.sync.syncNow);
    await tap(tester, find.text('Profile'));
    expect(app.account!.sync.phase.value, SyncPhase.offline);
    expect(find.textContaining('1 change waiting to sync'), findsOneWidget);

    // Signing out now warns first.
    await tap(tester, find.text('Sign out'));
    expect(find.text('Sign out and lose them'), findsOneWidget);
    await tap(tester, find.text('Cancel'));

    online = true;
    await tap(tester, find.byTooltip('Sync now'));
    expect(find.text('Up to date'), findsOneWidget);
    await finish(tester);
    expect(find.text('Email me a code'), findsNothing);
  });

  testWidgets('someone under 18 cannot continue', (tester) async {
    await signIn(tester);
    await agree(tester);
    await basics(tester, year: '2010');
    expect(find.textContaining('18 or older'), findsOneWidget);
    expect(find.text('About you'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('withdrawing consent closes the app’s screens', (tester) async {
    await signIn(tester);
    await agree(tester);
    await basics(tester);
    for (var i = 0; i < 3; i++) {
      await tap(tester, find.text('Skip'));
    }
    expect(find.text('Choose a goal'), findsOneWidget);
    await tap(tester, find.text('Profile'));
    await tap(tester, find.text('Health data consent'));
    await tap(tester, find.text('Withdraw'));
    expect(find.text('Before you start'), findsOneWidget);
    await finish(tester);
  });
}
