import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:fitness_core/fitness_core.dart';

import 'database.dart';

/// Every change a person makes goes through here. The record and its outbox
/// entry are saved in one step, so neither can exist without the other.
class LocalStore {
  LocalStore(this.db, {required this.userId, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDatabase db;
  final String userId;
  final DateTime Function() _now;

  /// Called after each saved change, to start a sync.
  void Function()? onChanged;

  DateTime now() => _now();

  /// Saves a new or changed record and returns its id. Throws [InvalidRecord]
  /// when a value is not acceptable, before anything is written.
  Future<String> save(
    SyncTable table,
    Map<String, Object?> data, {
    String? id,
  }) async {
    final recordId = id ?? newId();
    final clean = table.normalize(
      id: recordId,
      userId: userId,
      data: data,
      now: _now(),
    );
    await db.transaction(() async {
      final previous = await readRow(table, recordId);
      final editedAt = nextEditTime(_now(), previous?.editedAt);
      await writeRow(
        table,
        id: recordId,
        editedAt: editedAt,
        rev: previous?.rev ?? 0,
        data: clean,
      );
      await _enqueue(table, recordId, editedAt, deleted: false);
    });
    onChanged?.call();
    return recordId;
  }

  Future<void> delete(SyncTable table, String id) async {
    await db.transaction(() async {
      final previous = await readRow(table, id);
      if (previous == null) return;
      await removeRow(table, id);
      await _enqueue(
        table,
        id,
        nextEditTime(_now(), previous.editedAt),
        deleted: true,
      );
    });
    onChanged?.call();
  }

  Future<void> _enqueue(
    SyncTable table,
    String id,
    DateTime editedAt, {
    required bool deleted,
  }) => db
      .into(db.outbox)
      .insertOnConflictUpdate(
        OutboxCompanion.insert(
          recordTable: table.name,
          recordId: id,
          changeId: newId(),
          deleted: deleted,
          editedAt: formatInstant(editedAt),
          error: const Value(null),
        ),
      );

  // The calls below work on any synced table, by name, for the sync engine.

  TableInfo _info(SyncTable table) =>
      db.allTables.firstWhere((t) => t.actualTableName == table.name);

  Future<({DateTime editedAt, int rev, Map<String, Object?> data})?> readRow(
    SyncTable table,
    String id,
  ) async {
    final row = await db
        .customSelect(
          'SELECT * FROM ${table.name} WHERE id = ?',
          variables: [Variable(id)],
        )
        .getSingleOrNull();
    if (row == null) return null;
    return (
      editedAt: DateTime.parse(row.read<String>('edited_at')),
      rev: row.read<int>('rev'),
      data: {
        for (final f in table.fields)
          f.name: switch ((f.type, row.data[f.name])) {
            (_, null) => null,
            (FieldType.textList, final v) =>
              (jsonDecode(v! as String) as List).cast<String>(),
            (FieldType.real, final v) => (v! as num).toDouble(),
            (_, final v) => v,
          },
      },
    );
  }

  Future<void> writeRow(
    SyncTable table, {
    required String id,
    required DateTime editedAt,
    required int rev,
    required Map<String, Object?> data,
  }) async {
    final values = <String, Object?>{
      'id': id,
      'edited_at': formatInstant(editedAt),
      'rev': rev,
      for (final f in table.fields)
        f.name: f.type == FieldType.textList && data[f.name] != null
            ? jsonEncode(data[f.name])
            : data[f.name],
    };
    final updates = [for (final c in values.keys.skip(1)) '$c = excluded.$c']
        .join(', ');
    await db.customInsert(
      'INSERT INTO ${table.name} (${values.keys.join(', ')}) '
      'VALUES (${List.filled(values.length, '?').join(', ')}) '
      'ON CONFLICT (id) DO UPDATE SET $updates',
      variables: [for (final v in values.values) Variable(v)],
      updates: {_info(table)},
    );
  }

  Future<void> removeRow(SyncTable table, String id) => db.customUpdate(
    'DELETE FROM ${table.name} WHERE id = ?',
    variables: [Variable(id)],
    updates: {_info(table)},
    updateKind: UpdateKind.delete,
  );

  // What the screens show.

  Stream<Profile?> watchProfile() => (db.select(
    db.profiles,
  )..where((t) => t.id.equals(userId))).watchSingleOrNull();

  /// The goal chosen most recently is the one in use.
  Stream<Goal?> watchGoal() =>
      (db.select(db.goals)
            ..orderBy([
              (t) => OrderingTerm.desc(t.activatedAt),
              (t) => OrderingTerm.desc(t.id),
            ])
            ..limit(1))
          .watchSingleOrNull();

  /// Newest first.
  Stream<List<Measurement>> watchMeasurements() =>
      (db.select(db.measurements)..orderBy([
            (t) => OrderingTerm.desc(t.measuredAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
          .watch();

  Stream<List<Consent>> watchConsents() => db.select(db.consents).watch();

  Stream<Entitlement?> watchEntitlement() =>
      db.select(db.entitlements).watchSingleOrNull();

  Stream<List<OutboxEntry>> watchOutbox() => db.select(db.outbox).watch();

  /// The saved fields of a record, to change some and pass back to [save].
  Future<Map<String, Object?>> fieldsOf(SyncTable table, String id) async =>
      (await readRow(table, id))?.data ?? {};
}
