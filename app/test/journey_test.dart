import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fitness_app/data/device_storage_io.dart';
import 'package:fitness_app/app_state.dart';
import 'package:fitness_app/config.dart';
import 'package:fitness_app/logic/place.dart';
import 'package:fitness_app/sync/sync_engine.dart';
import 'package:fitness_app/ui/goal_card.dart';
import 'package:fitness_app/ui/app.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'auth_test.dart' show MemorySecrets;
import 'fake_web_view.dart';

/// Goes through the app as a person would, with a stand-in server.
void main() {
  final user = newId();
  late DateTime now;
  late Directory folder;
  late AppState app;
  late List<Map<String, Object?>> pushed;
  late List<RemoteRecord> plan;
  late List<Object?> planRequests;
  var online = true;

  http.Response json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );

  /// The week as the real server would send it.
  List<RemoteRecord> planRecords(DateTime week, HealthLimits limits) {
    RemoteRecord record(SyncTable table, Map<String, Object?> data) =>
        RemoteRecord(
          table: table.name,
          id: newId(),
          rev: 5,
          editedAt: now.toUtc(),
          deleted: false,
          data: data,
        );
    Map<String, Object?> latest(SyncTable table) => table.normalize(
      id: user,
      userId: user,
      data:
          pushed.lastWhere((c) => c['table'] == table.name)['data']!
              as Map<String, Object?>,
      now: now,
    );
    final settings = trainingSettingsOf(
      latest(profilesTable),
      latest(goalsTable)['type'] as String?,
    )!;
    final head = record(plansTable, {
      'source': 'suggested',
      'week_start': formatDate(week),
      'settings': settings.fingerprint,
      'rules_version': planRulesVersion,
    });
    final records = [head];
    for (final s in planWeek(week: week, settings: settings, limits: limits)) {
      final session = record(planSessionsTable, {
        'plan_id': head.id,
        'day': formatDate(s.day),
        'kind': s.kind.wire,
        'title': s.title,
        'minutes': s.minutes,
      });
      records.add(session);
      for (final (n, i) in s.items.indexed) {
        records.add(
          record(planItemsTable, {
            'plan_session_id': session.id,
            'block': i.block,
            'position': n,
            'exercise_id': i.exercise.id,
            'sets': i.sets,
            'reps': i.reps,
            'seconds': i.seconds,
            'rest_seconds': i.rest,
            'swapped_from': i.swappedFrom,
          }),
        );
      }
    }
    return records;
  }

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
          'records': [for (final r in plan) r.toJson()],
          'next_since': 9,
          'more': false,
          'reset': false,
        });
      case '/v1/plans/weekly':
        final body = jsonDecode(request.body) as Map<String, Object?>;
        planRequests.add(body['limits']);
        final fresh = planRecords(
          DateTime.parse('${body['week_start']}T00:00:00Z'),
          HealthLimits.fromJson(body['limits'])!,
        );
        plan = [
          for (final r in plan)
            RemoteRecord(
              table: r.table,
              id: r.id,
              rev: 6,
              editedAt: now.toUtc(),
              deleted: true,
              data: const {},
            ),
          ...fresh,
        ];
        return json({'plan_id': fresh.first.id, 'created': true});
      default:
        return json({});
    }
  }

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() {
    online = true;
    pushed = [];
    plan = [];
    planRequests = [];
    now = DateTime.utc(2026, 12, 28, 9);
    deviceOffset = (_) => Duration.zero;
    folder = Directory.systemTemp.createTempSync('fitness');
    app = AppState(
      config: const AppConfig(
        apiUrl: 'http://api.test',
        authUrl: 'http://api.test/auth',
        authKey: '',
      ),
      secrets: MemorySecrets(),
      storage: FolderStorage(
        () async => folder,
        openDatabase: (_, _) => NativeDatabase.memory(),
      ),
      client: MockClient(server),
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

  Future<void> country(WidgetTester tester, String name) async {
    await tap(tester, find.byKey(const Key('country')));
    await tester.enterText(find.byKey(const Key('find-country')), name);
    await settle(tester);
    await tap(tester, find.widgetWithText(ListTile, name));
  }

  Future<void> basics(
    WidgetTester tester, {
    String year = '1990',
    String from = 'United Kingdom',
  }) async {
    await country(tester, from);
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
    expect(
      find.descendant(
        of: find.byType(GoalCard),
        matching: find.byType(LinearProgressIndicator),
      ),
      findsNWidgets(2),
    );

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
    expect(
      find.descendant(
        of: find.byType(GoalCard),
        matching: find.byType(LinearProgressIndicator),
      ),
      findsOneWidget,
    );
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

  testWidgets('get a plan, then train without a connection', (tester) async {
    await signIn(tester);
    await agree(tester);
    await basics(tester);
    for (final answer in ['Gym', 'Yoga', 'Tai Chi or Qigong']) {
      await tap(tester, find.text(answer));
    }
    await tap(tester, find.text('5').last);
    await tap(tester, find.text('45'));
    await tap(tester, find.text('Intermediate'));
    await tap(tester, find.text('Full gym'));
    await tap(tester, find.text('Continue'));
    await tap(tester, find.text('Build muscle'));
    await tap(tester, find.text('Continue'));
    await tap(tester, find.text('Skip'));

    // The health check comes before any plan.
    expect(planRequests, isEmpty);
    await tap(tester, find.text('Answer now'));
    await tap(tester, find.text('Save'));
    expect(find.text('Choose one'), findsOneWidget);
    await tap(tester, find.text('Knees'));
    await tap(tester, find.text('No'));
    await tap(tester, find.text('Save'));
    await settle(tester);
    expect(planRequests, [
      {
        'areas': ['knees'],
        'easy': false,
        'pregnant': false,
      },
    ]);
    expect(jsonEncode(pushed), isNot(contains('knees')));
    online = false;
    expect(find.text('Start workout'), findsOneWidget);

    await tap(tester, find.text('Plan'));
    expect(find.textContaining('Monday, today'), findsOneWidget);
    expect(find.text('Rest'), findsNWidgets(2));
    await tap(tester, find.byTooltip('Share this week'));
    expect(find.textContaining('My training week'), findsWidgets);
    expect(find.textContaining('Mon, '), findsWidgets);
    await tester.pageBack();
    await settle(tester);
    await tap(tester, find.textContaining('Monday, today'));
    expect(find.text('Warm-up'), findsOneWidget);
    expect(find.text('Cool-down'), findsOneWidget);

    // Look at the first lift and swap it.
    final data = await tester.runAsync(
      () => app.account!.store.watchPlanItems('2026-12-28').first,
    );
    final monday = plan
        .firstWhere(
          (r) => r.table == 'plan_sessions' && r.data['day'] == '2026-12-28',
        )
        .id;
    final first = data!.firstWhere(
      (i) => i.planSessionId == monday && i.block == 'main',
    );
    await tap(tester, find.text(exerciseLibrary[first.exerciseId]!.name));
    await tap(tester, find.text('Swap for another exercise'));
    final other = alternativesTo(
      exerciseLibrary[first.exerciseId]!,
      const Suitability(
        level: 2,
        gear: {'full_gym'},
        limits: HealthLimits(areas: {'knees'}),
      ),
    ).first;
    await tap(tester, find.text(other.name));
    expect(find.text(other.name), findsWidgets);
    await tester.pageBack();
    await settle(tester);

    await tap(tester, find.text('Start workout'));
    await tap(tester, find.widgetWithText(FilledButton, 'Start'));
    expect(find.text('Get ready'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Get ready'), findsNothing);
    await tap(tester, find.widgetWithText(FilledButton, 'Done'));
    await tap(tester, find.text('Skip warm-up'));

    // One set with a weight, taken back and entered again.
    expect(find.text(other.name), findsOneWidget);
    await tester.enterText(find.byKey(const Key('set-weight')), '95');
    await tap(tester, find.byTooltip('More weight'));
    await tap(tester, find.byTooltip('More reps'));
    await tap(tester, find.text('Set 1 done'));
    expect(find.text('Rest'), findsOneWidget);
    expect(find.textContaining('Set 1: 100 lb'), findsOneWidget);
    // On a wide window the exercises to come stay in view.
    tester.view.physicalSize = const Size(1280, 800);
    await settle(tester);
    expect(find.text('Cool-down'), findsNothing);
    expect(find.text('Warm-up'), findsOneWidget);
    expect(find.byTooltip('All exercises'), findsNothing);
    tester.view.physicalSize = const Size(390, 844);
    await settle(tester);

    // Its video opens in the app, and the rest waits meanwhile.
    final webViews = FakeWebViews();
    WebViewPlatform.instance = webViews;
    addTearDown(() => publishExercises(const []));
    publishExercises([
      exerciseFromJson({
        ...exerciseToJson(other),
        'web_video': {'url': 'https://youtu.be/dQw4w9WgXcQ', 'embed': true},
      }),
    ]);
    await tap(tester, find.text('Pause'));
    await tap(tester, find.text('Resume'));
    await tap(tester, find.text('Watch video'));
    expect(find.byKey(const Key('web-view')), findsOneWidget);
    expect(find.text('Open in YouTube'), findsOneWidget);
    expect(
      '${webViews.opened.single}',
      'http://api.test/watch/youtube/dQw4w9WgXcQ?play=1',
    );
    await tester.pump(const Duration(minutes: 10));
    await tester.pageBack();
    await settle(tester);
    expect(webViews.opened.last, Uri.parse('about:blank'));
    expect(find.text('Rest'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    await tap(tester, find.text('Undo'));
    expect(find.text('Set 1 done'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('set-weight')), '100');
    await tap(tester, find.text('Set 1 done'));
    await tap(tester, find.text('Skip rest'));

    // Leave, look around and come back to the same set.
    await tap(tester, find.byTooltip('Close'));
    await tap(tester, find.text('Continue later'));
    await tester.pageBack();
    await settle(tester);
    await tap(tester, find.text('Today'));
    await tap(tester, find.text('Continue workout'));
    expect(find.text('Set 2 done'), findsOneWidget);

    now = now.add(const Duration(minutes: 40));
    await tap(tester, find.byTooltip('Close'));
    await tap(tester, find.text('Finish now'));
    expect(find.text('Well done'), findsOneWidget);
    await tap(tester, find.text('About right'));
    await tap(tester, find.text('Save and share'));
    expect(find.text('What to show'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    expect(find.text('Workout done'), findsOneWidget);

    await tap(tester, find.text('Progress'));
    expect(find.text('1 done this week, 5 planned'), findsOneWidget);
    await tap(tester, find.textContaining('40 min'));
    expect(find.textContaining('100 lb'), findsOneWidget);
    await tap(tester, find.byTooltip('Share workout'));
    Finder sharedText(String part) => find.descendant(
      of: find.byKey(const Key('share-text')),
      matching: find.textContaining(part),
      matchRoot: true,
    );
    expect(sharedText('40 min'), findsOneWidget);
    expect(sharedText('100 lb'), findsNothing);
    await tap(tester, find.text('Weights lifted'));
    expect(sharedText('100 lb'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    await tester.pageBack();
    await settle(tester);

    // Everything arrives once the connection is back.
    pushed.clear();
    online = true;
    await tap(tester, find.text('Profile'));
    await tap(tester, find.byTooltip('Sync now'));
    await settle(tester);
    expect(find.text('Up to date'), findsOneWidget);
    Iterable<Map<String, Object?>> sent(SyncTable table) =>
        pushed.where((c) => c['table'] == table.name && c['op'] == 'upsert');
    expect(sent(workoutLogsTable).length, 1);
    expect(sent(workoutSetsTable).length, 2);
    final log = sent(workoutLogsTable).single['data']! as Map;
    expect(log['rating'], 'right');
    final swap = sent(planItemsTable).single['data']! as Map;
    expect(swap['swapped_from'], first.exerciseId);

    expect(find.text('Knees'), findsOneWidget);
    await tap(tester, find.text('Picture credits'));
    expect(find.textContaining('Bryl Lim'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    await finish(tester);
  });

  testWidgets('choose a gym program, then change it', (tester) async {
    await signIn(tester);
    await agree(tester);
    await basics(tester);
    expect(find.text('Gym program'), findsNothing);
    await tap(tester, find.text('Gym'));
    expect(find.textContaining('The app picks'), findsOneWidget);
    await tap(tester, find.text('Push, Pull, Legs'));
    expect(find.textContaining('Push is chest'), findsOneWidget);
    await tap(tester, find.text('3').last);
    await tap(tester, find.text('60'));
    await tap(tester, find.text('Intermediate'));
    await tap(tester, find.text('Full gym'));
    await tap(tester, find.text('Continue'));
    await tap(tester, find.text('Build muscle'));
    await tap(tester, find.text('Continue'));
    await tap(tester, find.text('Skip'));
    await tap(tester, find.text('Answer now'));
    await tap(tester, find.text('No'));
    await tap(tester, find.text('Save'));
    await settle(tester);
    await tap(tester, find.text('Plan'));
    for (final part in ['Push', 'Pull', 'Legs']) {
      expect(find.text(part), findsOneWidget);
    }

    await tap(tester, find.text('Profile'));
    expect(find.text('Gym, Push, Pull, Legs'), findsOneWidget);
    await tap(tester, find.text('Training'));
    await tap(tester, find.text('Double Body Part'));
    await tap(tester, find.text('Save'));
    await tap(tester, find.text('Plan'));
    await tap(tester, find.text('Update plan'));
    await settle(tester);
    expect(find.text('Update plan'), findsNothing);
    for (final part in [
      'Chest and triceps',
      'Back and biceps',
      'Legs and shoulders',
    ]) {
      expect(find.text(part), findsOneWidget);
    }
    await tap(tester, find.text('Chest and triceps'));
    await tester.pageBack();
    await settle(tester);
    await finish(tester);
  });

  testWidgets('the day follows the country, past midnight and on a journey', (
    tester,
  ) async {
    // Still Monday in London, already Tuesday in Karachi.
    now = DateTime.utc(2026, 12, 28, 20, 30);
    String? date() =>
        tester.widget<Text>(find.byKey(const Key('today-date'))).data;
    Map<String, Object?> last(String table) =>
        pushed.lastWhere((c) => c['table'] == table)['data']!
            as Map<String, Object?>;

    await signIn(tester);
    await agree(tester);
    await tap(tester, find.text('Continue'));
    expect(find.text('Choose one'), findsOneWidget);
    await basics(tester, from: 'Pakistan');
    for (var i = 0; i < 3; i++) {
      await tap(tester, find.text('Skip'));
    }
    expect(date(), 'Tuesday, December 29, 2026');
    await tester.runAsync(app.account!.sync.syncNow);
    expect(last('profiles')['time_zone'], 'Asia/Karachi');
    expect(last('measurements')['measured_on'], '2026-12-29');
    expect(last('measurements')['measured_at'], '2026-12-28T20:30:00.000Z');

    // Nothing is touched while midnight passes.
    now = DateTime.utc(2026, 12, 29, 19, 0, 5);
    await tester.pump(const Duration(minutes: 1));
    expect(date(), 'Wednesday, December 30, 2026');
    await tester.enterText(find.byKey(const Key('weigh-in')), '191');
    await tap(tester, find.widgetWithText(FilledButton, 'Save'));

    // A country with several clocks asks for a city, not a time zone.
    await tap(tester, find.text('Change country'));
    await country(tester, 'United States');
    await tap(tester, find.text('Save'));
    expect(find.text('Choose one'), findsOneWidget);
    await tap(tester, find.textContaining('Los Angeles'));
    expect(find.textContaining('11:00 AM on Tuesday'), findsOneWidget);
    await tap(tester, find.text('Save'));
    expect(date(), 'Tuesday, December 29, 2026');

    // What was logged keeps its date, and can still be opened and changed.
    await tap(tester, find.text('Progress'));
    expect(find.text('Dec 30, 2026'), findsOneWidget);
    await tap(tester, find.widgetWithText(ListTile, '191 lb'));
    await tap(tester, find.widgetWithText(OutlinedButton, 'Dec 30, 2026'));
    expect(tester.takeException(), isNull);
    await tap(tester, find.text('OK'));
    await tap(tester, find.text('Save'));
    await finish(tester);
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
