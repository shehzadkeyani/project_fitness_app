@Timeout(Duration(minutes: 3))
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fitness_app/app_state.dart';
import 'package:fitness_app/billing/shop.dart';
import 'package:fitness_app/config.dart';
import 'package:fitness_app/reminders/notifier.dart';
import 'package:fitness_app/reminders/reminders.dart';
import 'package:fitness_app/ui/app.dart';
import 'package:fitness_app/ui/subscription.dart';
import 'package:fitness_app/ui/your_data.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/fitness_server.dart' show PracticeBilling;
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
  void close() => _inner.close();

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

class _Notifier implements Notifier {
  bool allowed = false;
  List<Reminder> shown = const [];

  @override
  Future<bool> allow() async => allowed;

  @override
  Future<void> replaceAll(List<Reminder> reminders) async => shown = reminders;
}

/// A store on a phone that has not opened for sales, or cannot be reached.
class _PhoneShop implements Shop {
  _PhoneShop({this.problem});
  final ShopProblem? problem;
  int restored = 0;

  @override
  Future<void> open(String userId) async {}
  @override
  Future<Map<Period, Price>?> prices() async =>
      problem == null ? null : throw problem!;
  @override
  Future<Purchase> buy(Period period) async => Purchase.cancelled;
  @override
  Future<void> Function()? get restore =>
      () async => restored++;
}

/// Pays, cancels, exports and deletes through the screens, with the real API
/// and practice payments.
void main() {
  late TestBackend backend;
  late Directory folder;
  var now = DateTime(2027, 1, 4, 12, 30); // a Monday

  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    folder = Directory.systemTemp.createTempSync('subscription');
    backend = await TestBackend.start(
      migrations: '../server/migrations',
      now: () => now,
      billing: (_) => PracticeBilling(
        address: Uri.parse('http://practice.test'),
        now: () => now,
      ),
    );
  });
  setUp(() => now = DateTime(2027, 1, 4, 12, 30));
  tearDownAll(() async {
    await backend.stop();
    folder.deleteSync(recursive: true);
  });

  Future<
    ({
      AppState app,
      _Client client,
      _Notifier notifier,
      List<Uri> opened,
      Future<void> Function() settle,
      Future<void> Function(Finder) tap,
      Future<void> Function(bool Function() done) until,
      Future<void> Function(String action) atPaymentPage,
      Future<void> Function() end,
    })
  >
  start(WidgetTester tester, {Shop? shop}) async {
    // The test tool blocks real connections unless told otherwise.
    HttpOverrides.global = null;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final user = newId();
    final client = _Client(user);
    final notifier = _Notifier();
    final opened = <Uri>[];
    final app = AppState(
      config: AppConfig(
        apiUrl: '${backend.url}',
        authUrl: 'http://auth.test/auth',
        authKey: '',
      ),
      secrets: MemorySecrets(),
      folder: () async => folder,
      client: client,
      openDatabase: (_, _) => NativeDatabase.memory(),
      now: () => now,
      notifier: notifier,
      shopFor: (_, api) =>
          shop ??
          BrowserShop(
            api,
            launch: (url) async {
              opened.add(url);
              return true;
            },
          ),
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

    /// For work that takes a moment on the real clock.
    Future<void> until(bool Function() done) async {
      for (var i = 0; i < 50 && !done(); i++) {
        await settle();
      }
      expect(done(), isTrue, reason: 'took too long');
    }

    Future<void> tap(Finder finder) async {
      await tester.pump(const Duration(milliseconds: 300));
      await tester.ensureVisible(finder);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(finder);
      await settle();
    }

    /// Presses a button on the payment page that the app opened.
    Future<void> atPaymentPage(String action) async {
      final page = backend.url.resolve('${opened.last.path}/$action');
      final answer = await tester.runAsync(() => http.post(page));
      expect(answer!.statusCode, 200);
    }

    /// The test fails if anything still waits after it.
    Future<void> end() async {
      var out = app.account == null;
      if (!out) unawaited(app.signOut().then((_) => out = true));
      await until(() => out);
      await tester.pumpWidget(const SizedBox());
      await settle();
      client.close();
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
    return (
      app: app,
      client: client,
      notifier: notifier,
      opened: opened,
      settle: settle,
      tap: tap,
      until: until,
      atPaymentPage: atPaymentPage,
      end: end,
    );
  }

  testWidgets('subscribing in the browser opens the app by itself', (
    tester,
  ) async {
    final t = await start(tester);
    await t.tap(find.text('Profile'));
    expect(find.textContaining('Free month, 30 days left'), findsOneWidget);
    await t.tap(find.text('Subscription'));
    expect(find.text('Keep everything after your free month'), findsOneWidget);
    expect(find.text('Costs 50% less than paying monthly'), findsOneWidget);
    expect(find.textContaining('You still have 30 free days'), findsOneWidget);

    await t.tap(find.text(r'$9.99 a month'));
    await t.tap(find.text(r'Subscribe for $9.99 a month'));
    expect(t.opened.single.path, startsWith('/practice/'));
    expect(
      find.textContaining('Finish paying in your browser'),
      findsOneWidget,
    );

    await t.atPaymentPage('month');
    // The page asks every 10 seconds.
    await tester.pump(const Duration(seconds: 10));
    await t.settle();
    expect(find.text('You are subscribed'), findsOneWidget);
    expect(find.text('Renews on Feb 3, 2027'), findsOneWidget);
    expect(find.text('Paid by card, every month'), findsOneWidget);

    await t.atPaymentPage('cancel');
    await t.tap(find.text('Check again'));
    expect(find.text('Cancelled, open until Feb 3, 2027'), findsOneWidget);
    await t.end();
  });

  testWidgets('a free month that ended says what is closed and what stays', (
    tester,
  ) async {
    final t = await start(tester);
    now = DateTime(2027, 2, 8, 12, 30);
    await tester.runAsync(() => t.app.account!.sync.syncNow());
    await t.settle();
    await t.tap(find.text('Plan'));
    expect(find.byType(ClosedNotice), findsOneWidget);
    expect(find.textContaining('Your free month has ended.'), findsOneWidget);

    await t.tap(find.text('See subscription'));
    expect(find.text('Your free month has ended.'), findsOneWidget);
    expect(find.textContaining('you keep all your data'), findsOneWidget);
    await t.tap(find.text(r'Subscribe for $59.99 a year'));
    await t.atPaymentPage('year');
    await tester.pump(const Duration(seconds: 10));
    await t.settle();
    expect(find.text('You are subscribed'), findsOneWidget);

    // The week that could not be planned is planned without another tap.
    await t.tap(find.byTooltip('Back'));
    expect(find.byType(ClosedNotice), findsNothing);
    expect(
      await tester.runAsync(
        () => t.app.account!.store.db
            .select(t.app.account!.store.db.planSessions)
            .get(),
      ),
      contains(predicate<Object>((s) => '$s'.contains('2027-02-'))),
    );
    await t.end();
  });

  testWidgets('a store that is closed or out of reach is explained', (
    tester,
  ) async {
    final shop = _PhoneShop();
    final t = await start(tester, shop: shop);
    await t.tap(find.text('Profile'));
    await t.tap(find.text('Subscription'));
    expect(find.text('Not open yet'), findsOneWidget);
    expect(find.textContaining('Subscribe for'), findsNothing);
    await t.tap(find.text('Restore purchases'));
    expect(shop.restored, 1);
    expect(
      find.text('We found no open subscription for this account.'),
      findsOneWidget,
    );
    await t.end();
  });

  testWidgets('the store’s own problem is shown with a way to try again', (
    tester,
  ) async {
    final t = await start(
      tester,
      shop: _PhoneShop(problem: const ShopProblem('No connection.')),
    );
    await t.tap(find.text('Profile'));
    await t.tap(find.text('Subscription'));
    expect(find.text('No connection.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    await t.end();
  });

  testWidgets('reminders need permission, and follow the settings', (
    tester,
  ) async {
    final t = await start(tester);
    await t.tap(find.text('Profile'));
    await t.tap(find.text('Reminders'));
    await t.tap(find.text('Food log'));
    expect(find.textContaining('Allow notifications'), findsOneWidget);
    expect(find.text('8:00 PM'), findsNothing);

    t.notifier.allowed = true;
    await t.tap(find.text('Food log'));
    expect(find.text('8:00 PM'), findsOneWidget);
    await t.until(() => t.notifier.shown.isNotEmpty);
    expect(t.notifier.shown.first, (
      kind: ReminderKind.food,
      at: DateTime(2027, 1, 4, 20),
    ));

    await t.tap(find.text('Food log'));
    await t.until(() => t.notifier.shown.isEmpty);
    await t.end();
  });

  testWidgets('exporting hands over one file with everything', (tester) async {
    final t = await start(tester);
    await t.tap(find.text('Profile'));
    await t.tap(find.text('Export my data'));
    final page = tester.widget<ExportPage>(find.byType(ExportPage));
    expect(page.save, saveOrShare);
    // The same screen with a stand-in for the system's save window.
    Uint8ListAndName? saved;
    unawaited(
      Navigator.of(tester.element(find.byType(ExportPage))).push(
        MaterialPageRoute<void>(
          builder: (_) => ExportPage(
            save: (name, bytes, _) async {
              saved = (name: name, bytes: bytes);
              return true;
            },
          ),
        ),
      ),
    );
    await t.settle();
    await t.tap(find.text('Export').last);
    await t.until(() => saved != null);
    expect(saved!.name, 'personal-care-2027-01-04.zip');
    final files = ZipDecoder().decodeBytes(saved!.bytes);
    expect(files.map((f) => f.name), contains('measurements.csv'));
    await t.end();
  });

  testWidgets('deleting the account removes it here and on the server', (
    tester,
  ) async {
    final t = await start(tester);
    final user = t.app.account!.store.userId;
    await t.tap(find.text('Profile'));
    await t.tap(find.text('Delete my account'));
    await t.tap(find.text('Delete everything'));
    expect(t.app.account, isNotNull, reason: 'the word is not typed yet');

    await tester.enterText(find.byKey(const Key('delete-word')), 'delete');
    await tester.pump();
    t.client.online = false;
    await t.tap(find.text('Delete everything'));
    expect(find.textContaining('nothing was deleted'), findsOneWidget);
    expect(t.app.account, isNotNull);

    t.client.online = true;
    await t.tap(find.text('Delete everything'));
    await t.settle();
    expect(t.app.account, isNull);
    expect(find.text('Hello, Sam'), findsNothing);
    final left = await tester.runAsync(() async {
      final db = await backend.connect();
      final rows = await db.execute(
        "select 1 from app.profiles where user_id = '$user'",
      );
      await db.close();
      return rows.length;
    });
    expect(left, 0);
    await t.end();
  });
}

typedef Uint8ListAndName = ({String name, List<int> bytes});
