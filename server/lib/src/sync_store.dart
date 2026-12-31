import 'package:fitness_core/fitness_core.dart';
import 'package:postgres/postgres.dart';

import 'api_error.dart';
import 'billing.dart';

const trialDays = 30;

/// Reads and writes synced records. Every call acts for one user, and the
/// database refuses to show or change anyone else's rows.
class SyncStore {
  SyncStore(this._pool, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final Pool<void> _pool;
  final DateTime Function() _now;

  DateTime _serverTime() => DateTime.parse(formatInstant(_now()));

  Future<T> _asUser<T>(
    String userId,
    Future<T> Function(TxSession tx) body, {
    IsolationLevel? isolation,
  }) => _pool.runTx((tx) async {
    await tx.execute('set local role fitness_api');
    await tx.execute(
      Sql.named("select set_config('app.user_id', @user, true)"),
      parameters: {'user': userId},
    );
    return body(tx);
  }, settings: TransactionSettings(isolationLevel: isolation));

  /// Locks the person's counter, creating the account's records (and starting
  /// the free trial) the first time they are seen.
  Future<int> _lockRev(TxSession tx, String userId) async {
    final created = await tx.execute(
      Sql.named(
        'insert into app.user_state (user_id, rev) values (@user::uuid, 1) '
        'on conflict do nothing returning rev',
      ),
      parameters: {'user': userId},
    );
    if (created.isNotEmpty) {
      // Another device can hold a valid sign-in for up to an hour after the
      // account was deleted. It must not start a new one.
      final gone = await tx.execute(
        Sql.named(
          'select 1 from app.deleted_accounts where user_id = @user::uuid',
        ),
        parameters: {'user': userId},
      );
      if (gone.isNotEmpty) {
        throw const ApiError(401, 'signed_out', 'This account was deleted');
      }
      final now = _serverTime();
      await _write(
        tx,
        entitlementsTable,
        userId: userId,
        id: userId,
        rev: 1,
        editedAt: now,
        deletedAt: null,
        data: {
          'trial_ends_at': formatInstant(
            now.add(const Duration(days: trialDays)),
          ),
          'status': 'trial',
        },
      );
      return 1;
    }
    final row = await tx.execute(
      Sql.named(
        'select rev from app.user_state where user_id = @user::uuid for update',
      ),
      parameters: {'user': userId},
    );
    return row.single[0]! as int;
  }

  Future<PushResult> push(String userId, List<Change> changes) => _asUser(
    userId,
    (tx) async {
      var rev = await _lockRev(tx, userId);
      final startRev = rev;
      final now = _serverTime();
      final applied = <String>[];
      final rejected = <Rejection>[];
      Map<String, Object?>? access;

      for (final change in changes) {
        void reject(String code, String message) => rejected.add(
          Rejection(changeId: change.changeId, code: code, message: message),
        );

        final table = syncTables[change.table];
        if (table == null) {
          reject('unknown_table', 'This kind of record is not supported');
          continue;
        }
        if (table.serverOnly) {
          reject('read_only', 'This record is managed by the server');
          continue;
        }
        var data = const <String, Object?>{};
        if (!change.deleted) {
          try {
            data = table.normalize(
              id: change.id,
              userId: userId,
              data: change.data,
              // It can already be tomorrow where the person is, and that may
              // be the day they are old enough.
              now: now.add(const Duration(hours: 14)),
            );
          } on InvalidRecord catch (e) {
            reject('invalid_record', e.message);
            continue;
          }
          data = _clampInstants(table, data, now);
        }

        if (table.paid && !change.deleted) {
          access ??= await _entitlement(tx, userId);
          if (!wasPaidFor(access, change.editedAt)) {
            reject('subscription_required', 'This needs a subscription');
            continue;
          }
          if (table == customPlansTable) {
            final others = await tx.execute(
              Sql.named(
                'select 1 from app.custom_plans where user_id = @user::uuid '
                'and deleted_at is null and id <> @id::uuid',
              ),
              parameters: {'user': userId, 'id': change.id},
            );
            final before = await _find(tx, table, userId, change.id);
            if ((before?.deleted ?? true) && others.length >= maxCustomPlans) {
              reject(
                'plan_limit_reached',
                'You can keep $maxCustomPlans plans of your own',
              );
              continue;
            }
          }
        }

        // Swapping an exercise in a plan is allowed. Making a plan is not.
        if (table.editOnly &&
            (change.deleted ||
                (change.baseRev == 0 &&
                    await _find(tx, table, userId, change.id) == null))) {
          reject('read_only', 'This part of the plan cannot be changed');
          continue;
        }

        // Remember the edit first. If it is already known, an earlier send got
        // through and only its answer was lost.
        final fresh = await tx.execute(
          Sql.named(
            'insert into app.applied_changes (user_id, change_id, applied_at) '
            'values (@user::uuid, @change::uuid, @now::timestamptz) on conflict do nothing returning 1',
          ),
          parameters: {
            'user': userId,
            'change': change.changeId,
            'now': formatInstant(now),
          },
        );
        applied.add(change.changeId);
        if (fresh.isEmpty) continue;

        final current = await _find(tx, table, userId, change.id);
        // The device edited a record we once had and no longer do: it was
        // deleted so long ago that the marker is gone. The delete still wins.
        if (current == null && change.baseRev > 0) continue;

        final incoming = Version(
          editedAt: change.editedAt.isAfter(now) ? now : change.editedAt,
          deleted: change.deleted,
          data: data,
        );
        if (current != null && !incomingWins(current, incoming)) continue;

        rev++;
        await _write(
          tx,
          table,
          userId: userId,
          id: change.id,
          rev: rev,
          editedAt: incoming.editedAt,
          deletedAt: change.deleted ? now : null,
          data: data,
        );
      }

      if (rev != startRev) {
        await tx.execute(
          Sql.named(
            'update app.user_state set rev = @rev where user_id = @user::uuid',
          ),
          parameters: {'rev': rev, 'user': userId},
        );
      }
      return PushResult(rev: rev, applied: applied, rejected: rejected);
    },
  );

  /// Runs [body] with the person's records locked, so that two devices asking
  /// for the same thing at once are answered one after the other.
  Future<T> asWriter<T>(
    String userId,
    Future<T> Function(RecordWriter records) body,
  ) => _asUser(userId, (tx) async {
    final writer = RecordWriter._(
      this,
      tx,
      userId,
      _serverTime(),
      await _lockRev(tx, userId),
    );
    final start = writer._rev;
    final result = await body(writer);
    if (writer._rev != start) {
      await tx.execute(
        Sql.named(
          'update app.user_state set rev = @rev where user_id = @user::uuid',
        ),
        parameters: {'rev': writer._rev, 'user': userId},
      );
    }
    return result;
  });

  /// Everything changed after [since]. [full] marks the later pages of a pull
  /// that started from 0, which can never have missed a deletion.
  Future<PullResult> pull(
    String userId, {
    required int since,
    bool full = false,
    int limit = maxPullRecords,
  }) async {
    if (since == 0) await _asUser(userId, (tx) => _lockRev(tx, userId));
    // One consistent snapshot, so a push between two tables cannot be half seen.
    return _asUser(userId, isolation: IsolationLevel.repeatableRead, (
      tx,
    ) async {
      final state = await tx.execute(
        Sql.named(
          'select rev, purged_rev from app.user_state where user_id = @user::uuid',
        ),
        parameters: {'user': userId},
      );
      final rev = state.isEmpty ? 0 : state.single[0]! as int;
      final purged = state.isEmpty ? 0 : state.single[1]! as int;
      // `since > rev` means this database was restored from an older backup.
      if (since > rev || (since > 0 && !full && since < purged)) {
        return const PullResult(
          records: [],
          nextSince: 0,
          more: true,
          reset: true,
        );
      }
      final records = <RemoteRecord>[];
      for (final table in syncTables.values) {
        final rows = await tx.execute(
          Sql.named(
            'select to_jsonb(t) from app.${table.name} t '
            'where user_id = @user::uuid and rev > @since '
            '${since == 0 ? 'and deleted_at is null ' : ''}'
            'order by rev limit @limit',
          ),
          parameters: {'user': userId, 'since': since, 'limit': limit + 1},
        );
        records.addAll(
          rows.map((r) => _record(table, r[0]! as Map<String, Object?>)),
        );
      }
      records.sort((a, b) => a.rev.compareTo(b.rev));
      final more = records.length > limit;
      final page = more ? records.sublist(0, limit) : records;
      return PullResult(
        records: page,
        nextSince: more ? page.last.rev : rev,
        more: more,
        reset: false,
      );
    });
  }

  Future<Map<String, Object?>> entitlement(String userId) =>
      _asUser(userId, (tx) async {
        await _lockRev(tx, userId);
        return _entitlement(tx, userId);
      });

  /// Records what the stores say about this person's subscription, and returns
  /// the entitlement. [bought] is null when they never bought one.
  Future<Map<String, Object?>> setSubscription(
    String userId,
    Subscription? bought,
  ) => asWriter(userId, (records) async {
    final old = (await records.read(entitlementsTable)).single.data;
    final data = entitlementAfter(old, bought, records.now);
    if (data.entries.any((e) => e.value != old[e.key])) {
      await records.save(entitlementsTable, data, id: userId);
    }
    return data;
  });

  /// Only for the practice payment page, to try what happens at the end.
  Future<void> moveTrialEnd(String userId, DateTime end) =>
      asWriter(userId, (records) async {
        final old = (await records.read(entitlementsTable)).single.data;
        await records.save(entitlementsTable, {
          ...old,
          'trial_ends_at': formatInstant(end),
        }, id: userId);
      });

  /// Whether this person has an account here.
  Future<bool> knows(String userId) async => (await _pool.execute(
    Sql.named('select 1 from app.user_state where user_id = @user::uuid'),
    parameters: {'user': userId},
  )).isNotEmpty;

  /// People whose paid period has ended without news from the store.
  Future<List<String>> overdueSubscriptions() async => [
    for (final row in await _pool.execute(
      Sql.named(
        "select user_id::text from app.entitlements where status in ('active', 'grace') "
        'and renews_at < @now::timestamptz',
      ),
      parameters: {'now': formatInstant(_serverTime())},
    ))
      row[0]! as String,
  ];

  /// Removes everything this person has here, at once and for good.
  Future<void> deleteAccount(String userId) => _pool.runTx((tx) async {
    final parameters = {'user': userId, 'now': formatInstant(_serverTime())};
    await tx.execute(
      Sql.named(
        'insert into app.deleted_accounts (user_id, deleted_at) '
        'values (@user::uuid, @now::timestamptz) on conflict do nothing',
      ),
      parameters: parameters,
    );
    // Every other table follows this one.
    await tx.execute(
      Sql.named('delete from app.user_state where user_id = @user::uuid'),
      parameters: {'user': userId},
    );
  });

  /// Deleted accounts that the sign-in service or the stores may still have.
  Future<List<String>> unfinishedDeletions() async => [
    for (final row in await _pool.execute(
      'select user_id::text from app.deleted_accounts where finished_at is null',
    ))
      row[0]! as String,
  ];

  Future<void> deletionFinished(String userId) => _pool.execute(
    Sql.named(
      'update app.deleted_accounts set finished_at = @now::timestamptz '
      'where user_id = @user::uuid',
    ),
    parameters: {'user': userId, 'now': formatInstant(_serverTime())},
  );

  Future<Map<String, Object?>> _entitlement(TxSession tx, String userId) async {
    final rows = await tx.execute(
      Sql.named(
        'select to_jsonb(t) from app.entitlements t where user_id = @user::uuid',
      ),
      parameters: {'user': userId},
    );
    return _record(
      entitlementsTable,
      rows.single[0]! as Map<String, Object?>,
    ).data;
  }

  /// Forgets deletions and handled edits older than [tombstoneDays]. Run daily.
  Future<int> purge() async {
    final cutoff = formatInstant(
      _serverTime().subtract(const Duration(days: tombstoneDays)),
    );
    final tables = syncTables.keys;
    final users = await _pool.execute(
      Sql.named(
        [
          for (final t in tables)
            'select user_id from app.$t where deleted_at < @cutoff::timestamptz',
        ].join(' union '),
      ),
      parameters: {'cutoff': cutoff},
    );
    var removed = 0;
    for (final user in users) {
      await _pool.runTx((tx) async {
        final parameters = {'user': user[0], 'cutoff': cutoff};
        await tx.execute(
          Sql.named(
            'select 1 from app.user_state where user_id = @user::uuid for update',
          ),
          parameters: {'user': user[0]},
        );
        var highest = 0;
        for (final t in tables) {
          final gone = await tx.execute(
            Sql.named(
              'delete from app.$t where user_id = @user::uuid '
              'and deleted_at < @cutoff::timestamptz returning rev',
            ),
            parameters: parameters,
          );
          removed += gone.length;
          for (final row in gone) {
            if (row[0]! as int > highest) highest = row[0]! as int;
          }
        }
        await tx.execute(
          Sql.named(
            'update app.user_state set purged_rev = greatest(purged_rev, @rev) '
            'where user_id = @user::uuid',
          ),
          parameters: {'rev': highest, 'user': user[0]},
        );
      });
    }
    await _pool.execute(
      Sql.named(
        'delete from app.applied_changes where applied_at < @cutoff::timestamptz',
      ),
      parameters: {'cutoff': cutoff},
    );
    return removed;
  }

  Future<Version?> _find(
    TxSession tx,
    SyncTable table,
    String userId,
    String id,
  ) async {
    final rows = await tx.execute(
      Sql.named(
        'select to_jsonb(t) from app.${table.name} t '
        'where user_id = @user::uuid and id = @id::uuid',
      ),
      parameters: {'user': userId, 'id': id},
    );
    if (rows.isEmpty) return null;
    final r = _record(table, rows.single[0]! as Map<String, Object?>);
    return Version(editedAt: r.editedAt, deleted: r.deleted, data: r.data);
  }

  /// Table and column names come from [syncTables], never from a request.
  Future<void> _write(
    TxSession tx,
    SyncTable table, {
    required String userId,
    required String id,
    required int rev,
    required DateTime editedAt,
    required DateTime? deletedAt,
    required Map<String, Object?> data,
  }) async {
    final columns = [
      'edited_at',
      'deleted_at',
      'rev',
      for (final f in table.fields) f.name,
    ];
    final names = columns.join(', ');
    await tx.execute(
      Sql.named(
        'insert into app.${table.name} (user_id, id, $names) '
        'select user_id, id, $names from jsonb_populate_record(null::app.${table.name}, @row) '
        'on conflict (user_id, id) do update set '
        '${columns.map((c) => '$c = excluded.$c').join(', ')}',
      ),
      parameters: {
        'row': TypedValue(Type.jsonb, {
          ...data,
          'user_id': userId,
          'id': id,
          'rev': rev,
          'edited_at': formatInstant(editedAt),
          'deleted_at': deletedAt == null ? null : formatInstant(deletedAt),
        }),
      },
    );
  }

  RemoteRecord _record(SyncTable table, Map<String, Object?> row) {
    final deleted = row['deleted_at'] != null;
    return RemoteRecord(
      table: table.name,
      id: row['id']! as String,
      rev: row['rev']! as int,
      editedAt: _databaseTime(row['edited_at'])!,
      deleted: deleted,
      data: deleted
          ? const {}
          : {
              for (final f in table.fields)
                f.name: switch ((f.type, row[f.name])) {
                  (_, null) => null,
                  (FieldType.instant, final v) => formatInstant(
                    _databaseTime(v)!,
                  ),
                  (FieldType.real, final v) => (v! as num).toDouble(),
                  (FieldType.textList, final v) => (v! as List).cast<String>(),
                  (FieldType.amounts, final v) => amountsFrom(v),
                  (FieldType.numbers, final v) => [
                    for (final n in v! as List) (n as num).toDouble(),
                  ],
                  (_, final v) => v,
                },
            },
    );
  }

  DateTime? _databaseTime(Object? value) =>
      value == null ? null : DateTime.parse(value as String).toUtc();

  /// A device clock that runs ahead must not beat everyone else's later choice.
  Map<String, Object?> _clampInstants(
    SyncTable table,
    Map<String, Object?> data,
    DateTime now,
  ) {
    final latest = formatInstant(now);
    return {
      for (final f in table.fields)
        f.name:
            f.type == FieldType.instant &&
                data[f.name] != null &&
                (data[f.name]! as String).compareTo(latest) > 0
            ? latest
            : data[f.name],
    };
  }
}

/// One person's records, for work that only the server does.
class RecordWriter {
  RecordWriter._(this._store, this._tx, this.userId, this.now, this._rev);
  final SyncStore _store;
  final TxSession _tx;
  final String userId;
  final DateTime now;
  int _rev;

  /// Live records of [table]. [where] is SQL written by us, never by a caller,
  /// with [value] as `@value`.
  Future<List<RemoteRecord>> read(
    SyncTable table, {
    String where = 'true',
    Object? value,
  }) async {
    final rows = await _tx.execute(
      Sql.named(
        'select to_jsonb(t) from app.${table.name} t '
        'where user_id = @user::uuid and deleted_at is null and $where',
      ),
      parameters: {'user': userId, 'value': ?value},
    );
    return [
      for (final r in rows)
        _store._record(table, r[0]! as Map<String, Object?>),
    ];
  }

  /// Adds a record with a new id, or replaces the one that has [id].
  Future<String> save(
    SyncTable table,
    Map<String, Object?> data, {
    String? id,
  }) async {
    final recordId = id ?? newId();
    final previous = id == null
        ? null
        : await _store._find(_tx, table, userId, id);
    await _store._write(
      _tx,
      table,
      userId: userId,
      id: recordId,
      rev: ++_rev,
      editedAt: nextEditTime(now, previous?.editedAt),
      deletedAt: null,
      data: table.normalize(id: recordId, userId: userId, data: data, now: now),
    );
    return recordId;
  }

  Future<void> remove(SyncTable table, String id) => _store._write(
    _tx,
    table,
    userId: userId,
    id: id,
    rev: ++_rev,
    editedAt: now,
    deletedAt: now,
    data: const {},
  );
}
