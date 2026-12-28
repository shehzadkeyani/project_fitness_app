import 'ids.dart';
import 'schema.dart';
import 'time.dart';

const maxPushChanges = 200;
const maxPullRecords = 500;
const tombstoneDays = 90;

/// One edit sent from a device.
class Change {
  const Change({
    required this.changeId,
    required this.table,
    required this.id,
    required this.deleted,
    required this.editedAt,
    required this.baseRev,
    required this.data,
  });

  /// Identifies this edit, so sending it twice has no extra effect.
  final String changeId;
  final String table;
  final String id;
  final bool deleted;
  final DateTime editedAt;

  /// The server version this edit started from, or 0 for a new record.
  final int baseRev;
  final Map<String, Object?> data;

  Map<String, Object?> toJson() => {
    'change_id': changeId,
    'table': table,
    'id': id,
    'op': deleted ? 'delete' : 'upsert',
    'edited_at': formatInstant(editedAt),
    'base_rev': baseRev,
    if (!deleted) 'data': data,
  };

  factory Change.fromJson(Object? json) {
    if (json is! Map<String, Object?>) {
      throw const InvalidRecord('changes', 'must be a list of objects');
    }
    final changeId = json['change_id'];
    final table = json['table'];
    final id = json['id'];
    final op = json['op'];
    final editedAt = parseInstant(json['edited_at']);
    final baseRev = json['base_rev'] ?? 0;
    final data = json['data'];
    if (!isUuid(changeId)) {
      throw const InvalidRecord('change_id', 'must be a UUID');
    }
    if (!isUuid(id)) throw const InvalidRecord('id', 'must be a UUID');
    if (table is! String) throw const InvalidRecord('table', 'must be text');
    if (op != 'upsert' && op != 'delete') {
      throw const InvalidRecord('op', 'must be upsert or delete');
    }
    if (editedAt == null) {
      throw const InvalidRecord('edited_at', 'must be a UTC time');
    }
    if (baseRev is! int || baseRev < 0) {
      throw const InvalidRecord('base_rev', 'must be zero or more');
    }
    if (op == 'upsert' && data is! Map<String, Object?>) {
      throw const InvalidRecord('data', 'must be an object');
    }
    return Change(
      changeId: changeId! as String,
      table: table,
      id: id! as String,
      deleted: op == 'delete',
      editedAt: DateTime.parse(formatInstant(editedAt)),
      baseRev: baseRev,
      data: op == 'upsert' ? data! as Map<String, Object?> : const {},
    );
  }
}

class Rejection {
  const Rejection({
    required this.changeId,
    required this.code,
    required this.message,
  });
  final String changeId;
  final String code;
  final String message;

  Map<String, Object?> toJson() => {
    'change_id': changeId,
    'code': code,
    'message': message,
  };

  factory Rejection.fromJson(Map<String, Object?> json) => Rejection(
    changeId: json['change_id']! as String,
    code: json['code']! as String,
    message: json['message']! as String,
  );
}

class PushResult {
  const PushResult({
    required this.rev,
    required this.applied,
    required this.rejected,
  });
  final int rev;

  /// Change ids that are settled, including edits that lost to a newer one.
  final List<String> applied;
  final List<Rejection> rejected;

  Map<String, Object?> toJson() => {
    'rev': rev,
    'applied': applied,
    'rejected': [for (final r in rejected) r.toJson()],
  };

  factory PushResult.fromJson(Map<String, Object?> json) => PushResult(
    rev: json['rev']! as int,
    applied: (json['applied']! as List).cast<String>(),
    rejected: [
      for (final r in json['rejected']! as List)
        Rejection.fromJson(r as Map<String, Object?>),
    ],
  );
}

/// One record as the server holds it.
class RemoteRecord {
  const RemoteRecord({
    required this.table,
    required this.id,
    required this.rev,
    required this.editedAt,
    required this.deleted,
    required this.data,
  });
  final String table;
  final String id;
  final int rev;
  final DateTime editedAt;
  final bool deleted;
  final Map<String, Object?> data;

  Map<String, Object?> toJson() => {
    'table': table,
    'id': id,
    'rev': rev,
    'edited_at': formatInstant(editedAt),
    'deleted': deleted,
    if (!deleted) 'data': data,
  };

  factory RemoteRecord.fromJson(Map<String, Object?> json) => RemoteRecord(
    table: json['table']! as String,
    id: json['id']! as String,
    rev: json['rev']! as int,
    editedAt: DateTime.parse(json['edited_at']! as String),
    deleted: json['deleted']! as bool,
    data: (json['data'] as Map<String, Object?>?) ?? const {},
  );
}

class PullResult {
  const PullResult({
    required this.records,
    required this.nextSince,
    required this.more,
    required this.reset,
  });
  final List<RemoteRecord> records;

  /// Pass this as `since` next time.
  final int nextSince;
  final bool more;

  /// The device was away longer than deletions are remembered. It must pull
  /// again from 0 and drop whatever the server no longer has.
  final bool reset;

  Map<String, Object?> toJson() => {
    'records': [for (final r in records) r.toJson()],
    'next_since': nextSince,
    'more': more,
    'reset': reset,
  };

  factory PullResult.fromJson(Map<String, Object?> json) => PullResult(
    records: [
      for (final r in json['records']! as List)
        RemoteRecord.fromJson(r as Map<String, Object?>),
    ],
    nextSince: json['next_since']! as int,
    more: json['more']! as bool,
    reset: json['reset']! as bool,
  );
}
