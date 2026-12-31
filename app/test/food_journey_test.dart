@Timeout(Duration(minutes: 3))
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fitness_app/data/device_storage_io.dart';
import 'package:fitness_app/app_state.dart';
import 'package:fitness_app/config.dart';
import 'package:fitness_app/ui/app.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/fitness_server.dart' show FoodImport;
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
}

/// Plans, logs and reads food through the screens, with the real API.
void main() {
  late TestBackend backend;
  late Directory folder;
  final now = DateTime(2027, 1, 4, 12, 30); // a Monday

  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    folder = Directory.systemTemp.createTempSync('food');
    backend = await TestBackend.start(
      migrations: '../server/migrations',
      now: () => now,
    );
    final zip = writeZip(File('${folder.path}/usda.zip'), {
      for (final f in Directory('test/usda_day').listSync().whereType<File>())
        f.uri.pathSegments.last: f.readAsStringSync(),
    });
    final db = await backend.connect();
    await FoodImport(db).run([zip]);
    await db.close();
  });
  tearDownAll(() async {
    await backend.stop();
    folder.deleteSync(recursive: true);
  });

  testWidgets('plan meals, log food and see its nutrients', (tester) async {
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

    Future<void> tap(Finder finder) async {
      await tester.pump(const Duration(milliseconds: 300));
      await tester.ensureVisible(finder);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(finder, warnIfMissed: false);
      await settle();
    }

    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 50 && finder.evaluate().isEmpty; i++) {
        await settle();
      }
      expect(finder, findsAtLeast(1));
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

    // The food questions come before any meal plan.
    await tap(find.text('Set up meals'));
    await tap(find.text('Peanuts'));
    await tester.enterText(find.byKey(const Key('avoid')), 'mushrooms');
    await tap(find.text('Save'));
    await waitFor(find.byType(Checkbox));
    expect(find.textContaining('left for the day'), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(4));

    // Ticking the first meal takes its calories off the day.
    await tap(find.byType(Checkbox).first);
    final eaten = await tester.runAsync(
      () => app.account!.store.watchFoodLogs('2027').first,
    );
    expect(eaten!.single.planMealId, isNotNull);

    await tap(find.text('Add food'));
    await tap(find.text('Lunch'));

    // An everyday food takes one tap, or two to say how it was cooked.
    await tap(find.text('Eggs and dairy'));
    await tap(find.byTooltip('Add Egg, boiled, 1 egg'));
    expect(find.text('Egg, boiled added'), findsOneWidget);
    await tap(find.text('Egg').first);
    await tap(find.text('Scrambled'));
    expect(find.text('91 kcal'), findsOneWidget);
    await tap(find.text('Add').last);
    await tester.enterText(find.byKey(const Key('food-search')), 'banana');
    await tester.pump(const Duration(milliseconds: 400));
    await settle();
    await tap(find.text('Banana'));
    await tester.enterText(find.byKey(const Key('food-amount')), '2');
    await settle();
    await tap(find.text('Add').last);
    expect(find.text('Banana added'), findsOneWidget);

    // Without a connection, the same food is one tap away.
    client.online = false;
    await tester.enterText(find.byKey(const Key('food-search')), 'rice');
    await tester.pump(const Duration(milliseconds: 400));
    await settle();
    expect(find.textContaining('needs a connection'), findsOneWidget);
    expect(find.text('White rice, cooked'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('food-search')), '');
    await settle();
    await tap(find.text('Banana').last);
    await back();
    client.online = true;

    await tap(find.text('8 oz'));
    expect(find.text('8 of 108 oz'), findsOneWidget);

    await tap(find.text('See the day'));
    expect(find.text('Banana'), findsNWidgets(2));
    await tap(find.text('Vitamins and minerals'));
    expect(find.text('Magnesium'), findsOneWidget);
    await back();
    await tap(find.text('Banana').first);
    await tap(find.text('Remove'));
    expect(find.text('Banana'), findsOneWidget);
    await back();

    // Before the server has its food data, the app says so.
    await tester.runAsync(() async {
      final db = await backend.connect();
      await db.execute('delete from food.foods');
      await db.close();
    });
    await tap(find.text('Add food'));
    await tester.enterText(find.byKey(const Key('food-search')), 'fried fish');
    await tester.pump(const Duration(milliseconds: 400));
    await settle();
    expect(find.text('Fish, any kind'), findsOneWidget);
    expect(find.textContaining('is not loaded yet'), findsOneWidget);
    await back();

    await tap(find.text('Plan'));
    await tap(find.text('Meals'));
    await tap(find.byIcon(Icons.chevron_right).last);
    await tap(find.text('Swap for another meal'));
    final other = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(ListTile),
    );
    await tap(other.first);
    expect(find.text('Swap for another meal'), findsOneWidget);
    await back();
    await tap(find.text('Grocery list'));
    expect(find.text('Fruit and vegetables'), findsOneWidget);
    await back();
    await tap(find.text('Progress'));

    await tester.runAsync(app.account!.sync.syncNow);
    await settle();
    final swapped = await tester.runAsync(
      () => app.account!.store.watchPlanMeals('2027').first,
    );
    expect(swapped!.where((m) => m.swappedFrom != null), hasLength(1));
    expect(
      await tester.runAsync(
        () async => (await app.account!.store.watchOutbox().first).length,
      ),
      0,
    );
    await tester.runAsync(app.signOut);
    await settle();
    await tester.pumpWidget(const SizedBox());
    await settle();
  });
}
