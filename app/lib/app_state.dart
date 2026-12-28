import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import 'auth/auth_service.dart';
import 'auth/secret_store.dart';
import 'config.dart';
import 'data/database.dart';
import 'data/local_store.dart';
import 'data/open_database.dart';
import 'sync/content_sync.dart';
import 'sync/plan_sync.dart';
import 'sync/sync_api.dart';
import 'sync/sync_engine.dart';

/// Everything that belongs to the person who is signed in.
class Account {
  Account({
    required this.email,
    required this.store,
    required this.sync,
    required this.plans,
    required this.api,
    required this.content,
    required this.file,
  });
  final String email;
  final LocalStore store;
  final SyncEngine sync;
  final PlanSync plans;
  final SyncApi api;
  final ContentSync content;
  final File file;
}

class AppState extends ChangeNotifier {
  AppState({
    required AppConfig config,
    required SecretStore secrets,
    required this._folder,
    http.Client? client,
    QueryExecutor Function(File file, String key) openDatabase = openEncrypted,
    this.now = DateTime.now,
  }) : _config = config,
       _secrets = secrets,
       _http = client ?? http.Client(),
       _open = openDatabase {
    auth = AuthService(
      baseUrl: config.authUrl,
      publicKey: config.authKey,
      secrets: secrets,
      client: _http,
    );
  }

  final AppConfig _config;
  final SecretStore _secrets;
  final Future<Directory> Function() _folder;
  final http.Client _http;
  final QueryExecutor Function(File file, String key) _open;
  final DateTime Function() now;
  late final AuthService auth;

  bool loading = true;
  Object? startupError;
  Account? account;

  Future<void> start() async {
    loading = true;
    startupError = null;
    notifyListeners();
    try {
      final session = await auth.restore();
      if (session != null) await _openAccount(session);
    } catch (e) {
      startupError = e;
    }
    loading = false;
    notifyListeners();
  }

  /// Finishes sign-in. For the same person again, their data here is kept.
  Future<void> signIn(String email, String code) async {
    final session = await auth.verifyCode(email, code);
    if (account?.store.userId == session.userId) {
      unawaited(account!.sync.syncNow());
      return;
    }
    await _closeAccount();
    await _openAccount(session);
    notifyListeners();
  }

  Future<void> _openAccount(Session session) async {
    final folder = Directory(p.join((await _folder()).path, 'private'));
    await folder.create(recursive: true);
    final file = File(p.join(folder.path, '${session.userId}.db'));
    var key = await _secrets.read(_keyName(session.userId));
    if (key == null) {
      // Without its key an old file can never be read again. Start fresh and
      // let sync bring the data back.
      await deleteDatabaseFiles(file);
      key = newDatabaseKey();
      await _secrets.write(_keyName(session.userId), key);
    }
    final store = LocalStore(
      AppDatabase(_open(file, key)),
      userId: session.userId,
      now: now,
    );
    final api = SyncApi(
      baseUrl: Uri.parse(_config.apiUrl),
      token: auth.token,
      client: _http,
    );
    final sync = SyncEngine(store, api);
    // Listens before the first sync, which may be the one that needs a plan.
    final plans = PlanSync(store, api, sync);
    final content = ContentSync(
      folder: Directory(p.join(folder.parent.path, 'content')),
      baseUrl: Uri.parse(_config.apiUrl),
      client: _http,
      store: store,
      sync: sync,
    );
    await content.load();
    await sync.start();
    account = Account(
      email: session.email,
      store: store,
      sync: sync,
      plans: plans,
      api: api,
      content: content,
      file: file,
    );
  }

  String _keyName(String userId) => 'database_key_$userId';

  /// Signs out and removes this person's data from the device.
  Future<void> signOut({bool everywhere = false}) async {
    await auth.signOut(everywhere: everywhere);
    final old = account;
    await _closeAccount();
    if (old != null) {
      await deleteDatabaseFiles(old.file);
      await _secrets.delete(_keyName(old.store.userId));
    }
    notifyListeners();
  }

  Future<void> _closeAccount() async {
    final old = account;
    account = null;
    if (old == null) return;
    notifyListeners();
    old.plans.stop();
    await old.content.stop();
    await old.sync.stop();
    await old.store.db.close();
  }
}
