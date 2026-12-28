import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/foundation.dart';

import '../data/database.dart';
import '../data/local_store.dart';
import 'sync_api.dart';

enum SyncPhase { idle, syncing, offline, signedOut, updateRequired }

/// Copies changes between this device and the server in the background.
/// Nothing on screen ever waits for it.
class SyncEngine {
  SyncEngine(this._store, this._api);

  static const _everyFewMinutes = Duration(minutes: 3);
  static const _longestWait = Duration(minutes: 15);

  final LocalStore _store;
  final SyncApi _api;
  final phase = ValueNotifier(SyncPhase.idle);

  AppDatabase get _db => _store.db;
  Future<void>? _running;
  bool _again = false;
  bool _stopped = false;
  int _failures = 0;
  Timer? _timer;

  /// Starts syncing now and keeps going until [stop].
  Future<void> start() async {
    // An app or server update may have fixed whatever was refused before.
    await _db
        .update(_db.outbox)
        .write(const OutboxCompanion(error: Value(null)));
    _store.onChanged = () {
      if (_running != null) {
        _again = true;
      } else {
        _schedule(const Duration(milliseconds: 500));
      }
    };
    unawaited(syncNow());
  }

  Future<void> stop() async {
    _stopped = true;
    _store.onChanged = null;
    _timer?.cancel();
    await _running;
  }

  /// Whether this device has ever finished reading from the server.
  Future<bool> hasSynced() async => await _cursor() > 0;

  /// Syncs once. A call made while a sync is running starts one more after it.
  Future<void> syncNow() {
    if (_running != null) {
      _again = true;
      return _running!;
    }
    return _running = _loop().whenComplete(() => _running = null);
  }

  Future<void> _loop() async {
    do {
      if (_stopped) return;
      _again = false;
      _timer?.cancel();
      phase.value = SyncPhase.syncing;
      try {
        await _push();
        await _pull();
        _failures = 0;
        phase.value = SyncPhase.idle;
        _schedule(_everyFewMinutes);
      } on Unreachable catch (e) {
        phase.value = SyncPhase.offline;
        _schedule(e.retryAfter ?? _backoff());
        return;
      } on SignedOut {
        phase.value = SyncPhase.signedOut;
        return;
      } on UpdateRequired {
        phase.value = SyncPhase.updateRequired;
        return;
      } catch (_) {
        // Something unexpected. Edits are still in the outbox, so try later.
        phase.value = SyncPhase.offline;
        _schedule(_backoff());
        return;
      }
    } while (_again);
  }

  /// 5, 10, 20 seconds and so on up to 15 minutes, with some randomness so
  /// that many devices do not all return at the same moment.
  Duration _backoff() {
    final base = min(
      _longestWait.inSeconds,
      5 * pow(2, min(_failures++, 10)).toInt(),
    );
    return Duration(
      milliseconds: (base * 1000 * (0.75 + Random().nextDouble() * 0.25))
          .round(),
    );
  }

  void _schedule(Duration wait) {
    if (_stopped) return;
    _timer?.cancel();
    _timer = Timer(wait, syncNow);
  }

  Future<void> _push() async {
    while (!_stopped) {
      final changes = await _db.transaction(_nextChanges);
      if (changes.isEmpty) return;
      final result = await _api.push(changes);
      await _db.transaction(() async {
        // Matching on the change id leaves any newer edit in place.
        await (_db.delete(
          _db.outbox,
        )..where((t) => t.changeId.isIn(result.applied))).go();
        for (final r in result.rejected) {
          await (_db.update(_db.outbox)
                ..where((t) => t.changeId.equals(r.changeId)))
              .write(OutboxCompanion(error: Value(r.message)));
        }
      });
      if (result.applied.isEmpty && result.rejected.isEmpty) return;
    }
  }

  Future<List<Change>> _nextChanges() async {
    final entries =
        await (_db.select(_db.outbox)
              ..where((t) => t.error.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.editedAt)])
              ..limit(maxPushChanges))
            .get();
    final changes = <Change>[];
    for (final e in entries) {
      final row = e.deleted
          ? null
          : await _store.readRow(syncTables[e.recordTable]!, e.recordId);
      changes.add(
        Change(
          changeId: e.changeId,
          table: e.recordTable,
          id: e.recordId,
          deleted: e.deleted,
          editedAt: DateTime.parse(e.editedAt),
          baseRev: row?.rev ?? 0,
          data: row?.data ?? const {},
        ),
      );
    }
    return changes;
  }

  Future<int> _cursor() async {
    final row = await (_db.select(
      _db.syncState,
    )..where((t) => t.key.equals('since'))).getSingleOrNull();
    return row == null ? 0 : int.parse(row.value);
  }

  Future<void> _setCursor(int since) => _db
      .into(_db.syncState)
      .insertOnConflictUpdate(
        SyncStateCompanion.insert(key: 'since', value: '$since'),
      );

  Future<void> _pull() async {
    var since = await _cursor();
    // A pull from the very start runs to the end before the cursor is saved.
    // If it is interrupted, it starts over, which is safe.
    var full = since == 0;
    final seen = <String>{};
    while (!_stopped) {
      final page = await _api.pull(since: since, full: full);
      if (page.reset) {
        since = 0;
        full = true;
        seen.clear();
        continue;
      }
      await _db.transaction(() async {
        for (final record in page.records) {
          await _apply(record);
          if (full) seen.add('${record.table}/${record.id}');
        }
        if (full && !page.more) await _dropMissing(seen);
        if (!full || !page.more) await _setCursor(page.nextSince);
      });
      since = page.nextSince;
      if (!page.more) return;
    }
  }

  Future<void> _apply(RemoteRecord remote) async {
    final table = syncTables[remote.table];
    // A newer server may send tables this version does not know.
    if (table == null) return;
    final pending =
        await (_db.select(_db.outbox)..where(
              (t) =>
                  t.recordTable.equals(remote.table) &
                  t.recordId.equals(remote.id),
            ))
            .getSingleOrNull();
    final row = await _store.readRow(table, remote.id);
    if (pending != null) {
      final mine = Version(
        editedAt: DateTime.parse(pending.editedAt),
        deleted: pending.deleted,
        data: row?.data ?? const {},
      );
      final theirs = Version(
        editedAt: remote.editedAt,
        deleted: remote.deleted,
        data: remote.data,
      );
      if (!incomingWins(mine, theirs)) {
        // Ours will be sent. Remember which version it now replaces.
        if (row != null) {
          await _store.writeRow(
            table,
            id: remote.id,
            editedAt: row.editedAt,
            rev: remote.rev,
            data: row.data,
          );
        }
        return;
      }
      await (_db.delete(
        _db.outbox,
      )..where((t) => t.changeId.equals(pending.changeId))).go();
    }
    if (remote.deleted) {
      if (row != null) await _store.removeRow(table, remote.id);
    } else {
      await _store.writeRow(
        table,
        id: remote.id,
        editedAt: remote.editedAt,
        rev: remote.rev,
        data: remote.data,
      );
    }
  }

  /// After reading everything from the start, removes records the server no
  /// longer has, except those still waiting to be sent.
  Future<void> _dropMissing(Set<String> seen) async {
    final waiting = {
      for (final e in await _db.select(_db.outbox).get())
        '${e.recordTable}/${e.recordId}',
    };
    for (final table in syncTables.values) {
      final rows = await _db.customSelect('SELECT id FROM ${table.name}').get();
      for (final row in rows) {
        final id = row.read<String>('id');
        final key = '${table.name}/$id';
        if (!seen.contains(key) && !waiting.contains(key)) {
          await _store.removeRow(table, id);
        }
      }
    }
  }
}
