import 'dart:async';
import 'dart:js_interop';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/wasm.dart';
import 'package:web/web.dart' as web;

import 'device_storage.dart';

DeviceStorage deviceStorage() => BrowserStorage();

/// Keeps the database in the browser's own storage for this address.
///
/// It is not encrypted, unlike in the installed apps. A browser has no
/// keychain, so the key would lie next to the data and protect nothing. What
/// people read about this has to say so.
class BrowserStorage implements DeviceStorage {
  static final _engine = Uri.parse('sqlite3.wasm');
  static final _worker = Uri.parse('drift_worker.js');

  @override
  Future<QueryExecutor> openDatabase(String userId, String key) async {
    // Asks the browser not to clear it when the disk is nearly full. Some
    // browsers wait for the person's answer, so this does not.
    unawaited(_askToKeep());
    final opened = await WasmDatabase.open(
      databaseName: userId,
      sqlite3Uri: _engine,
      driftWorkerUri: _worker,
    );
    return opened.resolvedExecutor;
  }

  Future<void> _askToKeep() async {
    try {
      await web.window.navigator.storage.persist().toDart;
    } catch (_) {
      // Everything that was synced can come back from the account.
    }
  }

  @override
  Future<void> deleteDatabase(String userId) async {
    final found = await WasmDatabase.probe(
      sqlite3Uri: _engine,
      driftWorkerUri: _worker,
      databaseName: userId,
    );
    for (final database in found.existingDatabases) {
      if (database.$2 == userId) await found.deleteDatabase(database);
    }
  }

  @override
  Future<ContentFiles> contentFiles() async => _BrowserContent();
}

/// Videos play from the server, because browsers give little room.
class _BrowserContent implements ContentFiles {
  static const _key = 'published-content';
  final _addresses = <String, Uri>{};

  @override
  Future<String?> readIndex() async => web.window.localStorage.getItem(_key);

  @override
  Future<void> saveIndex(String index) async {
    try {
      web.window.localStorage.setItem(_key, index);
    } catch (_) {
      // Too large. It is fetched again at the next visit.
      web.window.localStorage.removeItem(_key);
    }
  }

  @override
  Future<Set<String>> videos() async => {};

  @override
  Future<bool> addVideo(
    String id,
    Uri server,
    int bytes,
    Future<Stream<List<int>>?> Function() download,
  ) async {
    _addresses[id] = server;
    return true;
  }

  @override
  Future<void> deleteVideo(String id) async => _addresses.remove(id);

  @override
  Uri videoAddress(String id) => _addresses[id]!;
}
