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
  /// when a value is not acceptable, before anything is written. [editedAt] is
  /// for conversions, so that they never win over a person's later edit.
  Future<String> save(
    SyncTable table,
    Map<String, Object?> data, {
    String? id,
    DateTime? editedAt,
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
      final time = nextEditTime(editedAt ?? _now(), previous?.editedAt);
      await writeRow(
        table,
        id: recordId,
        editedAt: time,
        rev: previous?.rev ?? 0,
        data: clean,
      );
      await _enqueue(table, recordId, time, deleted: false);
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

  /// Most recently set first.
  Stream<List<Target>> watchTargets() =>
      (db.select(db.targets)..orderBy([
            (t) => OrderingTerm.desc(t.setAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
          .watch();

  /// The first version kept one target inside the goal. Moves it to a target
  /// of its own. Safe to repeat, and on several devices.
  Future<void> moveGoalTarget(Goal goal) async {
    final kind = goal.targetKind;
    if (kind == null) return;
    final id = derivedId(goal.id, 'target');
    await db.transaction(() async {
      final saved = await fieldsOf(goalsTable, goal.id);
      if (saved['target_kind'] == null) return;
      if (goal.startValue != null && await readRow(targetsTable, id) == null) {
        await save(
          targetsTable,
          {
            'kind': kind,
            'start_value': goal.startValue,
            'target_value': goal.targetValue,
            'target_date': goal.targetDate,
            'set_at': goal.activatedAt,
          },
          id: id,
          editedAt: DateTime.parse(goal.activatedAt),
        );
      }
      await save(goalsTable, {
        ...saved,
        'target_kind': null,
        'target_value': null,
        'start_value': null,
        'target_date': null,
      }, id: goal.id);
    });
  }

  /// Newest first.
  Stream<List<Measurement>> watchMeasurements() =>
      (db.select(db.measurements)..orderBy([
            (t) => OrderingTerm.desc(t.measuredAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
          .watch();

  Stream<List<Plan>> watchPlans() => (db.select(
    db.plans,
  )..orderBy([(t) => OrderingTerm.asc(t.weekStart)])).watch();

  /// Sessions planned on [from] or later, in order.
  Stream<List<PlanSession>> watchSessions(String from) =>
      (db.select(db.planSessions)
            ..where((t) => t.day.isBiggerOrEqualValue(from))
            ..orderBy([
              (t) => OrderingTerm.asc(t.day),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch();

  /// The exercises of [watchSessions], in the order they are done.
  Stream<List<PlanItem>> watchPlanItems(String from) {
    final query =
        db.select(db.planSessionItems).join([
            innerJoin(
              db.planSessions,
              db.planSessions.id.equalsExp(db.planSessionItems.planSessionId),
              useColumns: false,
            ),
          ])
          ..where(db.planSessions.day.isBiggerOrEqualValue(from))
          ..orderBy([OrderingTerm.asc(db.planSessionItems.position)]);
    return query.watch().map(
      (rows) => [for (final r in rows) r.readTable(db.planSessionItems)],
    );
  }

  /// Newest first, including one still under way.
  Stream<List<WorkoutLog>> watchWorkouts() =>
      (db.select(db.workoutLogs)..orderBy([
            (t) => OrderingTerm.desc(t.startedAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
          .watch();

  /// Sets done since [from], a UTC time, oldest first.
  Stream<List<WorkoutSet>> watchSets(String from) =>
      (db.select(db.workoutSets)
            ..where((t) => t.doneAt.isBiggerOrEqualValue(from))
            ..orderBy([
              (t) => OrderingTerm.asc(t.doneAt),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch();

  /// Every set of one workout, however long ago.
  Future<List<WorkoutSet>> setsOf(String workoutId) =>
      (db.select(db.workoutSets)
            ..where((t) => t.workoutLogId.equals(workoutId))
            ..orderBy([(t) => OrderingTerm.asc(t.doneAt)]))
          .get();

  Future<void> deleteWorkout(String id) => db.transaction(() async {
    for (final s in await setsOf(id)) {
      await delete(workoutSetsTable, s.id);
    }
    await delete(workoutLogsTable, id);
  });

  // Kept on this device only.

  static const _limitsKey = 'health_limits', _replanKey = 'replan';

  /// What plans must work around, or null when it was never answered here.
  Stream<HealthLimits?> watchLimits() =>
      (db.select(
        db.syncState,
      )..where((t) => t.key.equals(_limitsKey))).watchSingleOrNull().map(
        (row) =>
            row == null ? null : HealthLimits.fromJson(jsonDecode(row.value)),
      );

  Future<void> saveLimits(HealthLimits limits) =>
      _note(_limitsKey, jsonEncode(limits.toJson()));

  /// Whether the days ahead must be planned again once there is a connection.
  Stream<bool> watchReplan() =>
      (db.select(db.syncState)..where((t) => t.key.equals(_replanKey)))
          .watchSingleOrNull()
          .map((row) => row != null);

  Future<void> setReplan(bool due) => due
      ? _note(_replanKey, '1')
      : (db.delete(db.syncState)..where((t) => t.key.equals(_replanKey))).go();

  Future<void> _note(String key, String value) => db
      .into(db.syncState)
      .insertOnConflictUpdate(
        SyncStateCompanion.insert(key: key, value: value),
      );

  Stream<List<Consent>> watchConsents() => db.select(db.consents).watch();

  Stream<Entitlement?> watchEntitlement() =>
      db.select(db.entitlements).watchSingleOrNull();

  Stream<List<OutboxEntry>> watchOutbox() => db.select(db.outbox).watch();

  /// The saved fields of a record, to change some and pass back to [save].
  Future<Map<String, Object?>> fieldsOf(SyncTable table, String id) async =>
      (await readRow(table, id))?.data ?? {};
}
