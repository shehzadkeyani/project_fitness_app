@Timeout(Duration(minutes: 3))
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fitness_app/data/device_storage_io.dart';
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
      Future<void> Function(FutureOr<bool> Function() done) until,
      Future<void> Function(Finder) see,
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
      storage: FolderStorage(
        () async => folder,
        openDatabase: (_, _) => NativeDatabase.memory(),
      ),
      client: client,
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

    /// Lets real network, file and database work go on, then redraws.
    Future<void> step(int milliseconds) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(Duration(milliseconds: milliseconds));
    }

    /// Lets animations finish.
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await step(100);
      }
    }

    /// Waits for a result, however slow the computer is. The app's clock moves
    /// slowly meanwhile, so that short notices are not missed.
    Future<void> until(FutureOr<bool> Function() done) async {
      final waited = Stopwatch()..start();
      while (true) {
        bool? answer;
        // Not awaited, because it may need a redraw to move on.
        unawaited(Future.sync(done).then((value) => answer = value));
        do {
          await step(20);
          if (waited.elapsed > const Duration(seconds: 30)) {
            fail('Took too long');
          }
        } while (answer == null);
        if (answer!) return;
      }
    }

    Future<void> see(Finder finder) async {
      try {
        await until(() => finder.evaluate().isNotEmpty);
      } on TestFailure {
        // Says what was looked for.
        expect(finder, findsOneWidget);
      }
      expect(finder, findsOneWidget);
    }

    Future<void> tap(Finder finder) async {
      await until(() => finder.evaluate().isNotEmpty);
      await settle();
      // Data that arrives can move it out of view again, so the tap comes right
      // after the check, with no redraw in between.
      await until(() async {
        await tester.ensureVisible(finder);
        await tester.pump();
        if (finder.hitTestable().evaluate().isEmpty) return false;
        await tester.tap(finder);
        return true;
      });
      await step(100);
    }

    /// Presses a button on the payment page that the app opened.
    Future<void> atPaymentPage(String action) async {
      await until(() => opened.isNotEmpty);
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
    await see(find.text('Hello, Sam'));
    return (
      app: app,
      client: client,
      notifier: notifier,
      opened: opened,
      settle: settle,
      tap: tap,
      until: until,
      see: see,
      atPaymentPage: atPaymentPage,
      end: end,
    );
  }

  testWidgets('subscribing in the browser opens the app by itself', (
    tester,
  ) async {
    final t = await start(tester);
    await t.tap(find.text('Profile'));
    await t.see(find.textContaining('Free month, 30 days left'));
    await t.tap(find.text('Subscription'));
    await t.see(find.text('Keep everything after your free month'));
    await t.see(find.text('Costs 50% less than paying monthly'));
    await t.see(find.textContaining('You still have 30 free days'));

    await t.tap(find.text(r'$9.99 a month'));
    await t.tap(find.text(r'Subscribe for $9.99 a month'));
    await t.until(() => t.opened.isNotEmpty);
    expect(t.opened.single.path, startsWith('/practice/'));
    await t.see(find.textContaining('Finish paying in your browser'));

    await t.atPaymentPage('month');
    // The page asks every 10 seconds.
    await tester.pump(const Duration(seconds: 10));
    await t.see(find.text('You are subscribed'));
    await t.see(find.text('Renews on Feb 3, 2027'));
    await t.see(find.text('Paid by card, every month'));

    await t.atPaymentPage('cancel');
    await t.tap(find.text('Check again'));
    await t.see(find.text('Cancelled, open until Feb 3, 2027'));
    await t.end();
  });

  testWidgets('a free month that ended says what is closed and what stays', (
    tester,
  ) async {
    final t = await start(tester);
    final db = t.app.account!.store.db;
    Future<bool> planned(String month) async {
      final sessions = await db.select(db.planSessions).get();
      return sessions.any((s) => s.day.startsWith(month));
    }

    // The free month starts when the server first hears of the person.
    await t.until(() => planned('2027-01-'));
    now = DateTime(2027, 2, 8, 12, 30);
    await t.until(() => t.app.account!.sync.syncNow().then((_) => true));
    await t.tap(find.text('Plan'));
    await t.see(find.byType(ClosedNotice));
    await t.see(find.textContaining('Your free month has ended.'));

    await t.tap(find.text('See subscription'));
    await t.see(find.text('Your free month has ended.'));
    await t.see(find.textContaining('you keep all your data'));
    await t.tap(find.text(r'Subscribe for $59.99 a year'));
    await t.atPaymentPage('year');
    await tester.pump(const Duration(seconds: 10));
    await t.see(find.text('You are subscribed'));

    // The week that could not be planned is planned without another tap.
    await t.tap(find.byTooltip('Back'));
    await t.until(() => find.byType(ClosedNotice).evaluate().isEmpty);
    await t.until(() => planned('2027-02-'));
    await t.end();
  });

  testWidgets('a store that is closed or out of reach is explained', (
    tester,
  ) async {
    final shop = _PhoneShop();
    final t = await start(tester, shop: shop);
    await t.tap(find.text('Profile'));
    await t.tap(find.text('Subscription'));
    await t.see(find.text('Not open yet'));
    expect(find.textContaining('Subscribe for'), findsNothing);
    await t.tap(find.text('Restore purchases'));
    await t.until(() => shop.restored == 1);
    await t.see(find.text('We found no open subscription for this account.'));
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
    await t.see(find.text('No connection.'));
    await t.see(find.text('Try again'));
    await t.end();
  });

  testWidgets('reminders need permission, and follow the settings', (
    tester,
  ) async {
    final t = await start(tester);
    await t.tap(find.text('Profile'));
    await t.tap(find.text('Reminders'));
    await t.tap(find.text('Food log'));
    await t.see(find.textContaining('Allow notifications'));
    expect(find.text('8:00 PM'), findsNothing);

    t.notifier.allowed = true;
    await t.tap(find.text('Food log'));
    await t.see(find.text('8:00 PM'));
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
    await t.see(find.byType(ExportPage));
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
    expect(saved!.name, 'fit-persona-2027-01-04.zip');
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
    await t.see(find.textContaining('nothing was deleted'));
    expect(t.app.account, isNotNull);

    t.client.online = true;
    await t.tap(find.text('Delete everything'));
    await t.until(() => t.app.account == null);
    await t.settle();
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
