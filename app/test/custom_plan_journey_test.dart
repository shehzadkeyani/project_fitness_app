@Timeout(Duration(minutes: 3))
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fitness_app/data/device_storage_io.dart';
import 'package:fitness_app/app_state.dart';
import 'package:fitness_app/config.dart';
import 'package:fitness_app/ui/app.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'auth_test.dart' show MemorySecrets;

/// Signs in without the sign-in service, and passes the rest to the API.
class _Client extends http.BaseClient {
  _Client(this.user);
  final String user;
  final _inner = http.Client();
  bool online = true;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (!online) throw const SocketException('offline');
    if (!request.url.path.startsWith('/auth/')) return _inner.send(request);
    final body = jsonEncode({
      'access_token': testToken(user),
      'refresh_token': 'r',
      'expires_in': 3600,
      'user': {'id': user, 'email': 'sam@example.com'},
    });
    return http.StreamedResponse(Stream.value(utf8.encode(body)), 200);
  }

  @override
  void close() => _inner.close();
}

/// Builds a plan, predicts it and follows it through the screens, with the
/// real API.
void main() {
  late TestBackend backend;
  late Directory folder;
  var now = DateTime(2027, 1, 4, 12, 30); // a Monday

  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    folder = Directory.systemTemp.createTempSync('custom_plan');
    backend = await TestBackend.start(
      migrations: '../server/migrations',
      now: () => now,
    );
  });
  tearDownAll(() async {
    await backend.stop();
    folder.deleteSync(recursive: true);
  });

  /// Signs in someone who is set up, and hands back what the tests do on the
  /// screens.
  Future<
    ({
      AppState app,
      http.Client client,
      Future<T> Function<T>(Future<T> Function()) finish,
      Future<void> Function() settle,
      Future<void> Function(Finder) tap,
      Future<void> Function() back,
      Future<void> Function() toPlans,
    })
  >
  start(WidgetTester tester) async {
    // The test tool blocks real connections unless told otherwise.
    HttpOverrides.global = null;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final user = newId();
    final client = _Client(user);
    final app = AppState(
      config: AppConfig(
        apiUrl: '${backend.url}',
        authUrl: 'http://auth.test/auth',
        authKey: '',
      ),
      secrets: MemorySecrets(),
      storage: FolderStorage(
        () async => folder,
        openDatabase: (_, _) => NativeDatabase.memory(),
      ),
      client: client,
      now: () => now,
    );

    /// Lets real network, file and database work finish, then redraws.
    Future<void> settle() async {
      for (var i = 0; i < 40; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    /// Runs [work] while the screen keeps going. It may have to wait for a sync
    /// that a tap started, which only moves on between redraws.
    Future<T> finish<T>(Future<T> Function() work) async {
      late T result;
      var done = false;
      unawaited(
        work().then((value) {
          result = value;
          done = true;
        }),
      );
      for (var i = 0; i < 50 && !done; i++) {
        await settle();
      }
      expect(done, isTrue, reason: 'took too long');
      return result;
    }

    Future<void> tap(Finder finder) async {
      await tester.pump(const Duration(milliseconds: 300));
      await tester.ensureVisible(finder);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(finder, warnIfMissed: false);
      await settle();
    }

    Future<void> back() async {
      await tap(find.byTooltip('Back'));
    }

    await tester.pumpWidget(FitnessApp(app: app, watchConnection: false));
    await tester.runAsync(() async {
      await app.start();
      await app.signIn('sam@example.com', '123456');
      final store = app.account!.store;
      for (final purpose in ['terms', 'health_data']) {
        await store.save(consentsTable, {
          'purpose': purpose,
          'wording_version': consentVersion,
          'agreed_at': formatInstant(now),
        });
      }
      await store.save(profilesTable, {
        'name': 'Sam Lee',
        'birth_month': 4,
        'birth_year': 1990,
        'sex': 'male',
        'height_cm': 178.0,
        'units': 'us',
        'daily_activity': 'sitting',
        'styles': ['gym'],
        'plan_days': 3,
        'session_minutes': 45,
        'level': 'beginner',
      }, id: user);
      await store.save(goalsTable, {
        'type': 'lose_fat',
        'activated_at': formatInstant(now),
      });
      await store.save(measurementsTable, {
        'kind': 'weight',
        'value': 87.0,
        'measured_on': '2027-01-04',
        'measured_at': formatInstant(now),
      });
      await store.saveLimits(const HealthLimits());
    });
    await settle();
    expect(find.text('Hello, Sam'), findsOneWidget);

    Future<void> toPlans() async {
      await tap(find.text('Plan'));
      await tap(find.text('My plans'));
    }

    return (
      app: app,
      client: client,
      finish: finish,
      settle: settle,
      tap: tap,
      back: back,
      toPlans: toPlans,
    );
  }

  testWidgets('build a plan, predict it and follow it', (tester) async {
    final (:app, :client, :finish, :settle, :tap, :back, :toPlans) =
        await start(tester);

    // Fill a plan with one activity and an ordinary day of food.
    await toPlans();
    await tap(find.text('Build your own plan'));
    await tester.enterText(find.byKey(const Key('name')), 'Swim and eat');
    await tap(find.text('Save'));
    expect(find.textContaining('Add workouts, food or both'), findsOneWidget);
    await tap(find.text('Add another activity'));
    await tester.enterText(find.byKey(const Key('activity-name')), 'Swimming');
    await tap(find.text('Wed'));
    await tap(find.text('Save'));
    expect(find.textContaining('Mon and Wed, 30 min'), findsOneWidget);

    await tap(find.text('Add a workout'));
    await tester.enterText(find.byKey(const Key('name')), 'Push day');
    await tap(find.text('Save'));
    await tap(find.text('Add exercises'));
    await tester.enterText(find.byKey(const Key('exercise-search')), 'press');
    await settle();
    await tap(find.byIcon(Icons.add).first);
    await tap(find.text('Done'));
    await tap(find.byType(ListTile).last);
    await tester.enterText(find.byKey(const Key('dose-sets')), '5');
    await tap(find.text('Save'));
    expect(find.textContaining('5 sets of'), findsOneWidget);
    await back();

    await tap(find.text('Add food for every day'));
    await tap(find.text('Eggs and dairy'));
    await tap(find.byTooltip('Add Egg, boiled, 1 egg'));
    await back();
    expect(find.textContaining('Breakfast, 1 egg'), findsOneWidget);
    expect(find.textContaining('daily needs met'), findsOneWidget);
    await tap(find.text('Vitamins and minerals'));
    expect(find.text('Magnesium'), findsOneWidget);
    await back();

    // One egg a day is far too little: it says so and still predicts.
    await tap(find.text('Predict my results'));
    expect(find.textContaining('in 12 weeks'), findsAtLeast(1));
    expect(find.text('This plan may not be safe'), findsOneWidget);
    expect(find.text('A safer version'), findsOneWidget);
    expect(find.textContaining('Low confidence'), findsNothing);
    await tap(find.text('Years'));
    await tester.enterText(find.byKey(const Key('period')), '6');
    await settle();
    expect(find.text('1 to 5'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('period')), '2');
    await settle();
    expect(find.textContaining('Low confidence after 1 year'), findsOneWidget);
    await back();

    // A sensible amount has no warning.
    await tap(find.textContaining('Breakfast, 1 egg'));
    await tester.enterText(find.byKey(const Key('plan-food-amount')), '28');
    await tap(find.text('Save'));
    await tap(find.text('Predict my results'));
    expect(find.text('This plan may not be safe'), findsNothing);
    await tap(find.text('Follow this plan from today'));
    expect(find.text('Stop following this plan'), findsOneWidget);
    await back();
    expect(find.text('Following'), findsOneWidget);
    expect(find.text('Predicted and real weight'), findsOneWidget);

    // Today now shows what the plan says.
    await tap(find.text('Today'));
    expect(find.textContaining('Swimming'), findsAtLeast(1));
    expect(find.textContaining('Push day'), findsAtLeast(1));

    await finish(app.account!.sync.syncNow);
    await settle();
    expect(
      await finish(
        () async => (await app.account!.store.watchOutbox().first).length,
      ),
      0,
    );

    // After the trial the plan can be read and followed, not changed.
    now = DateTime(2027, 2, 15, 12, 30);
    await finish(app.account!.sync.syncNow);
    await settle();
    await toPlans();
    expect(find.text('Building plans has stopped'), findsOneWidget);
    expect(find.text('Build your own plan'), findsNothing);
    await tap(find.text('Swim and eat').last);
    expect(find.text('Predict my results'), findsNothing);
    expect(find.text('Add a workout'), findsNothing);
    expect(find.text('Swimming'), findsOneWidget);
    await back();

    await finish(app.signOut);
    await settle();
    await tester.pumpWidget(const SizedBox());
    await settle();
    // An idle connection keeps a timer for 15 seconds, which fails the test.
    client.close();
  });

  testWidgets('compare with the suggested plan and correct it', (tester) async {
    now = DateTime(2027, 1, 4, 12, 30);
    final (:app, :client, :finish, :settle, :tap, :back, :toPlans) =
        await start(tester);
    final store = app.account!.store;
    Future<void> measure(String kind, double value) =>
        store.save(measurementsTable, {
          'kind': kind,
          'value': value,
          'measured_on': formatDate(now),
          'measured_at': formatInstant(now),
        });
    await finish(() async {
      await measure('neck', 39);
      await measure('belly', 97);
      for (final (kind, from, to) in [
        ('weight', 87.0, 82.0),
        ('belly', 97.0, 92.0),
      ]) {
        await store.save(targetsTable, {
          'kind': kind,
          'start_value': from,
          'target_value': to,
          'set_at': formatInstant(now),
        });
      }
    });
    await settle();
    await tap(find.text('Set up meals'));
    await tap(find.text('Save'));
    for (var i = 0; i < 50 && find.byType(Checkbox).evaluate().isEmpty; i++) {
      await settle();
    }

    // Start from what the app suggested and change it.
    await toPlans();
    await tap(find.text('Build your own plan'));
    await tester.enterText(find.byKey(const Key('name')), 'My mix');
    await tap(find.text('Save'));
    await tap(find.text('Start from my suggested workouts'));
    await tap(find.text('Start from my suggested meals'));
    expect(find.text('Start from my suggested meals'), findsNothing);
    await tap(find.text('Add another activity'));
    await tester.enterText(find.byKey(const Key('activity-name')), 'Hiking');
    await tester.enterText(find.byKey(const Key('activity-minutes')), '120');
    await tap(find.text('Sat'));
    await tap(find.text('Mon'));
    await tap(find.text('Save'));
    expect(find.textContaining('Sat, 120 min'), findsOneWidget);

    await tap(find.text('Predict my results'));
    expect(find.text('Your targets'), findsOneWidget);
    expect(find.textContaining('38.2 in to about'), findsOneWidget);
    await tap(find.text('Suggested plan'));
    expect(find.text('Side by side'), findsOneWidget);
    expect(find.text('Daily needs met'), findsOneWidget);
    await tap(find.text('Suggested plan').first);
    await tap(find.text('Follow this plan from today'));
    await back();

    // Four weeks later the scale has moved less than predicted.
    for (final kg in [86.9, 86.8, 86.6, 86.5]) {
      now = now.add(const Duration(days: 7));
      await finish(() => measure('weight', kg));
    }
    await finish(app.account!.sync.syncNow);
    await settle();
    await tap(find.text('Today'));
    await toPlans();
    expect(find.textContaining('over what we expected'), findsOneWidget);
    expect(find.textContaining('With your own numbers'), findsOneWidget);
    expect(find.text('Corrected by your weigh-ins'), findsOneWidget);

    await finish(app.signOut);
    await settle();
    await tester.pumpWidget(const SizedBox());
    await settle();
    // An idle connection keeps a timer for 15 seconds, which fails the test.
    client.close();
  });
}
