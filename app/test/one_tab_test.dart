import 'dart:io';

import 'package:drift/native.dart';
import 'package:fitness_app/app_state.dart';
import 'package:fitness_app/config.dart';
import 'package:fitness_app/data/device_storage_io.dart';
import 'package:fitness_app/ui/app.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'auth_test.dart' show MemorySecrets;

void main() {
  testWidgets('a tab stops when another takes over, and can come back', (
    tester,
  ) async {
    final folder = Directory.systemTemp.createTempSync('fitness_tab');
    addTearDown(() => folder.deleteSync(recursive: true));
    final user = newId();
    final secrets = MemorySecrets();
    var taken = 0;
    late Future<void> Function() lose;
    final app = AppState(
      config: const AppConfig(
        apiUrl: 'http://api.test',
        authUrl: 'http://auth.test',
        authKey: '',
      ),
      secrets: secrets,
      storage: FolderStorage(
        () async => folder,
        openDatabase: (_, _) => NativeDatabase.memory(),
      ),
      client: MockClient((_) async => http.Response('{}', 503)),
      takeOver: (onLost) async {
        taken++;
        lose = onLost;
      },
    );
    await tester.pumpWidget(FitnessApp(app: app, watchConnection: false));
    await tester.runAsync(() async {
      await app.start();
      expect(app.account, isNull);
      secrets.values['session'] =
          '{"user_id":"$user","email":"a@example.com","access_token":"a",'
          '"refresh_token":"r","expires_at":"2099-01-01T00:00:00.000Z"}';
      await app.start();
      expect(app.account, isNotNull);
      await lose();
    });
    await tester.pump();
    expect(app.account, isNull);
    expect(find.text('Fit Persona is open in another tab'), findsOneWidget);
    // The sign-in stays, because the other tab uses it.
    expect(secrets.values, contains('session'));

    await tester.runAsync(app.start);
    await tester.pump();
    expect(taken, 3);
    expect(app.account, isNotNull);
    expect(find.text('Use it here'), findsNothing);
    await tester.runAsync(lose);
    await tester.pumpWidget(const SizedBox());
  });
}
