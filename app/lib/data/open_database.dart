import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' show Database;

/// Opens the encrypted database in [file]. [key] is hex text.
QueryExecutor openEncrypted(File file, String key) {
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(key)) {
    throw ArgumentError('Bad database key');
  }
  return NativeDatabase.createInBackground(
    file,
    setup: (db) => _unlock(db, key),
  );
}

void _unlock(Database db, String key) {
  // Without the encrypting build of SQLite, `PRAGMA key` does nothing and
  // health data would be written in the clear. Refuse to continue.
  if (db.select('PRAGMA cipher').isEmpty) {
    throw StateError('This build cannot encrypt its database');
  }
  db.execute("PRAGMA key = '$key'");
  db.execute('PRAGMA journal_mode = WAL');
}

Future<void> deleteDatabaseFiles(File file) async {
  for (final suffix in ['', '-wal', '-shm', '-journal']) {
    final part = File('${file.path}$suffix');
    if (await part.exists()) await part.delete();
  }
}
